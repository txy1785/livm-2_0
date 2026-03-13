package com.yct.livm.web.front.controller;


import com.baomidou.mybatisplus.core.metadata.IPage;
import com.yct.livm.common.model.dto.ScheduleDTO;
import com.yct.livm.common.model.dto.TaskDTO;
import com.yct.livm.common.model.dto.TaskQueryDTO;
import com.yct.livm.common.model.dto.UpDataTaskDTO;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.model.vo.TodayTaskVO;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.ITaskService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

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

    /**
     * 分页查询任务列表
     */
    @PostMapping("/list")
    public Result<IPage<Task>> list(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestBody TaskQueryDTO queryDTO) {

        // 设置当前用户ID（只查询当前用户的任务）
        if (queryDTO == null) {
            queryDTO = new TaskQueryDTO();
        }
        Long userId = SecurityUtils.getCurrentUserId();


        IPage<Task> page = taskService.pageTasks(pageNum, pageSize, queryDTO, userId);
        return Result.success(page);
    }

    /**
     * 根据ID查询任务
     */
    @GetMapping("/{id}")
    public Result<Task> getById(@PathVariable Long id) {
        Long userId = SecurityUtils.getCurrentUserId();
        Task task = taskService.getTaskById(id, userId);
        return Result.success(task);
    }

    /**
     * 创建任务
     */
    @PostMapping
    public Result<Long> create(@Valid @RequestBody TaskDTO taskDTO) {
        Long userId = SecurityUtils.getCurrentUserId();
        Long taskId = taskService.createTask(taskDTO, userId);
        return Result.success(taskId);
    }

    /**
     * 更新任务
     */
    @PutMapping
    public Result<Boolean> update(@Valid @RequestBody UpDataTaskDTO upDataTaskDTO) {
        Long userId = SecurityUtils.getCurrentUserId();
        boolean success = taskService.updateTask(upDataTaskDTO, userId);
        return Result.success(success);
    }

    /**
     * 更新任务状态
     */
    @PutMapping("/{id}/status")
    public Result<Boolean> updateStatus(
            @PathVariable Long id,
            @RequestParam Integer status) {
        Long userId = SecurityUtils.getCurrentUserId();
        boolean success = taskService.updateTaskStatus(id, status, userId);
        return Result.success(success);
    }

    /**
     * 任务延期
     */
    @PutMapping("/{id}/extend")
    public Result<Boolean> extendTask(@PathVariable Long id,
                                @RequestParam(required = false) LocalDateTime extendTime) {
        Long userId = SecurityUtils.getCurrentUserId();
        boolean success = taskService.updateTaskEndTime(id, extendTime, userId);
        return Result.success(success);
    }

    /**
     * 设为今日待办
     */
    @PutMapping("/{id}/today")
    public Result<Boolean> setToday(@PathVariable Long id) {
        Long userId = SecurityUtils.getCurrentUserId();
        boolean success = taskService.setTaskAsToday(id, userId);
        return Result.success(success);
    }

    /**
     * 删除任务（逻辑删除）
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {
        Long userId = SecurityUtils.getCurrentUserId();
        // 先验证权限
        taskService.getTaskById(id, userId);
        // 删除
        // boolean success = taskService.removeById(id);
        boolean success = taskService.logicDeleteById(id, userId);
        return Result.success(success);
    }

    /**
     * 获取今日任务列表（聚合：今日截止 + 已逾期 + 进行中）
     * @return
     */
    @GetMapping("/today")
    public Result<List<TodayTaskVO>> getTodayTasks() {
        Long userId = SecurityUtils.getCurrentUserId();
        List<TodayTaskVO> tasks = taskService.getTodayTasks(userId);
        return Result.success(tasks);
    }

    /**
     * 为待办安排执行时间（创建关联日程）
     */
    @PostMapping("/{taskId}/schedule")
    public Result<Long> createScheduleForTask(
            @PathVariable Long taskId,
            @Valid @RequestBody ScheduleDTO scheduleDTO) {
        Long userId = SecurityUtils.getCurrentUserId();
        Long scheduleId = taskService.createScheduleForTask(taskId, scheduleDTO, userId);
        return Result.success(scheduleId);
    }

    /**
     * 取消待办的日程关联
     */
    @DeleteMapping("/{taskId}/schedule/{scheduleId}")
    public Result<Boolean> removeScheduleLink(
            @PathVariable Long taskId,
            @PathVariable Long scheduleId) {
        Long userId = SecurityUtils.getCurrentUserId();
        boolean success = taskService.removeScheduleLink(taskId, scheduleId, userId);
        return Result.success(success);
    }
}