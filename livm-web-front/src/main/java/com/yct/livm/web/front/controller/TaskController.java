package com.yct.livm.web.front.controller;


import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.TaskDTO;
import com.yct.livm.common.model.dto.TaskQueryDTO;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.front.service.ITaskService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:00
 * @Description: 任务管理控制器
 */
@RestController
@RequestMapping("/front/task")
public class TaskController {

    @Autowired
    private ITaskService taskService;

    // TODO: 权限控制部分会讲解如何获取当前登录用户ID
    // 这里先用临时方法，后续会替换为从SecurityContext获取
    private Long getCurrentUserId() {
        // 临时返回1，实际应该从SecurityContext获取
        return 1L;
    }

    /**
     * 分页查询任务列表
     */
    @GetMapping("/list")
    public Result<IPage<Task>> list(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            TaskQueryDTO queryDTO) {

        // 设置当前用户ID（只查询当前用户的任务）
        if (queryDTO == null) {
            queryDTO = new TaskQueryDTO();
        }
        queryDTO.setUserId(getCurrentUserId());

        IPage<Task> page = taskService.pageTasks(pageNum, pageSize, queryDTO);
        return Result.success(page);
    }

    /**
     * 根据ID查询任务
     */
    @GetMapping("/{id}")
    public Result<Task> getById(@PathVariable Long id) {
        Task task = taskService.getTaskById(id, getCurrentUserId());
        return Result.success(task);
    }

    /**
     * 创建任务
     */
    @PostMapping
    public Result<Long> create(@Valid @RequestBody TaskDTO taskDTO) {
        Long taskId = taskService.createTask(taskDTO, getCurrentUserId());
        return Result.success(taskId);
    }

    /**
     * 更新任务
     */
    @PutMapping
    public Result<Boolean> update(@Valid @RequestBody TaskDTO taskDTO) {
        if (taskDTO.getId() == null) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "任务ID不能为空");
        }
        boolean success = taskService.updateTask(taskDTO, getCurrentUserId());
        return Result.success(success);
    }

    /**
     * 更新任务状态
     */
    @PutMapping("/{id}/status")
    public Result<Boolean> updateStatus(
            @PathVariable Long id,
            @RequestParam Integer status) {
        boolean success = taskService.updateTaskStatus(id, status, getCurrentUserId());
        return Result.success(success);
    }

    /**
     * 删除任务（逻辑删除）
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {
        // 先验证权限
        taskService.getTaskById(id, getCurrentUserId());
        // 删除
        boolean success = taskService.removeById(id);
        return Result.success(success);
    }
}