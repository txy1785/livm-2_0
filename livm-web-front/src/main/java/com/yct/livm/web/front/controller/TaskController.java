package com.yct.livm.web.front.controller;


import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.front.service.ITaskService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:03
 * @Description:
 */
@RestController
@RequestMapping("/api/task")
public class TaskController {

    @Autowired
    private ITaskService taskService;

    @GetMapping("/list")
    public Result<IPage<Task>> list(@RequestParam(defaultValue = "1") Integer pageNum,
                                    @RequestParam(defaultValue = "10") Integer pageSize,
                                    @RequestParam(required = false) Integer status) {
        Page<Task> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<Task> wrapper = new LambdaQueryWrapper<>();
        if (status != null) {
            wrapper.eq(Task::getStatus, status);
        }
        wrapper.eq(Task::getDelFlag, 0);
        wrapper.orderByDesc(Task::getCreateTime);
        return Result.success(taskService.page(page, wrapper));
    }

    @GetMapping("/{id}")
    public Result<Task> getById(@PathVariable Long id) {
        Task task = taskService.getById(id);
        if (task == null) {
            return Result.error("任务不存在");
        }
        return Result.success(task);
    }

    @PostMapping
    public Result<Long> add(@RequestBody Task task) {
        // 保存任务,Mybatis-Plus的save方法会自动回填主键ID到task对象中
        boolean success = taskService.save(task);
        if (!success) {
            return Result.error(500, "新增任务失败,请重试");
        }
        return Result.success(task.getId());
    }

    @PutMapping("/{id}")
    public Result<Long> update(@PathVariable Long id, @RequestBody Task task) {
        task.setId(id);
        taskService.updateById(task);
        return Result.success(id);
    }

    @PutMapping("/{id}/status")
    public Result<Long> updateStatus(@PathVariable Long id, @RequestParam Integer status) {
        Task task = new Task();
        task.setId(id);
        task.setStatus(status);
        taskService.updateById(task);
        return Result.success(id);
    }

    @DeleteMapping("/{id}")
    public Result<Long> delete(@PathVariable Long id) {
        taskService.removeById(id);
        return Result.success(id);
    }
}
