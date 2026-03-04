package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.ScheduleDTO;
import com.yct.livm.common.model.dto.ScheduleQueryDTO;
import com.yct.livm.common.model.dto.TaskDTO;
import com.yct.livm.common.model.dto.UpDataScheduleDTO;
import com.yct.livm.common.model.pojo.Schedule;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IScheduleService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:04
 * @Description: 日程管理控制器
 */
@Tag(name = "日程管理", description = "日程管理相关接口")
@RestController
@RequestMapping("/front/schedule")
public class ScheduleController {

    @Autowired
    private IScheduleService scheduleService;

    // TODO: 权限控制部分会讲解如何获取当前登录用户ID
    private Long getCurrentUserId() {
        return 1L; // 临时返回1
    }

    /**
     * 分页查询日程列表
     */
    @Operation(summary = "分页查询日程列表", description = "支持按标题、日期等条件查询日程")
    @PostMapping("/list")
    public Result<IPage<Schedule>> list(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestBody(required = false) ScheduleQueryDTO queryDTO) {

        // 设置当前用户ID
        if (queryDTO == null) {
            queryDTO = new ScheduleQueryDTO();
        }
        Long userId = SecurityUtils.getCurrentUserId();
        queryDTO.setUserId(userId);

        IPage<Schedule> page = scheduleService.pageSchedules(pageNum, pageSize, queryDTO);
        return Result.success(page);
    }

    /**
     * 根据日期查询日程列表
     */
    @Operation(summary = "根据日期查询日程", description = "获取指定日期的所有日程")
    @GetMapping("/date")
    public Result<List<Schedule>> getByDate(
            @Parameter(description = "日期，格式：yyyy-MM-dd", example = "2026-01-15")
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate scheduleDate) {
        Long userId = SecurityUtils.getCurrentUserId();
        List<Schedule> schedules = scheduleService.
                getSchedulesByDate(scheduleDate, userId);
        return Result.success(schedules);
    }

    /**
     * 根据日期范围批量查询日程列表（优化性能，减少请求次数）
     */
    @Operation(summary = "根据日期范围批量查询日程", description = "获取指定日期范围内的所有日程，用于日历视图优化")
    @GetMapping("/range")
    public Result<List<Schedule>> getByDateRange(
            @Parameter(description = "开始日期，格式：yyyy-MM-dd", example = "2026-01-01")
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @Parameter(description = "结束日期，格式：yyyy-MM-dd", example = "2026-01-31")
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate) {
        Long userId = SecurityUtils.getCurrentUserId();
        List<Schedule> schedules = scheduleService.getSchedulesByDateRange(startDate, endDate, userId);
        return Result.success(schedules);
    }

    /**
     * 根据ID查询日程
     */
    @Operation(summary = "获取日程详情", description = "根据ID获取日程详细信息")
    @GetMapping("/{id}")
    public Result<Schedule> getById(
            @Parameter(description = "日程ID")
            @PathVariable Long id) {
        Long userId = SecurityUtils.getCurrentUserId();
        Schedule schedule = scheduleService.getScheduleById(id, userId);
        return Result.success(schedule);
    }

    /**
     * 创建日程
     */
    @Operation(summary = "创建日程", description = "创建新的日程，支持时间冲突检测")
    @PostMapping
    public Result<Long> create(@Valid @RequestBody ScheduleDTO scheduleDTO) {
        Long userId = SecurityUtils.getCurrentUserId();
        Long scheduleId = scheduleService.createSchedule(scheduleDTO, userId);
        return Result.success(scheduleId);
    }

    /**
     * 更新日程
     */
    @Operation(summary = "更新日程", description = "更新现有日程信息")
    @PutMapping
    public Result<Boolean> update(@Valid @RequestBody UpDataScheduleDTO upDataScheduleDTO) {
        Long userId = SecurityUtils.getCurrentUserId();
        boolean success = scheduleService.updateSchedule(upDataScheduleDTO, userId);
        return Result.success(success);
    }

    /**
     * 删除日程（逻辑删除）
     */
    @Operation(summary = "删除日程", description = "逻辑删除日程，不会真正删除数据")
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(
            @Parameter(description = "日程ID")
            @PathVariable Long id) {
        Long userId = SecurityUtils.getCurrentUserId();
        boolean success = scheduleService.logicDeleteById(id, userId);
        return Result.success(success);
    }

    /**
     * 从日程创建关联待办
     */
    @Operation(summary = "从日程创建待办", description = "为日程创建关联待办，用于跟进后续事项")
    @PostMapping("/{scheduleId}/task")
    public Result<Long> createTaskForSchedule(
            @PathVariable Long scheduleId,
            @Valid @RequestBody TaskDTO taskDTO) {
        Long userId = SecurityUtils.getCurrentUserId();
        Long taskId = scheduleService.createTaskForSchedule(scheduleId, taskDTO, userId);
        return Result.success(taskId);
    }
}
