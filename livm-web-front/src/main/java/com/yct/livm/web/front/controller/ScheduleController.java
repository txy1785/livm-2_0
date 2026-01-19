package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.ScheduleDTO;
import com.yct.livm.common.model.dto.ScheduleQueryDTO;
import com.yct.livm.common.model.dto.UpDataScheduleDTO;
import com.yct.livm.common.model.pojo.Schedule;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.front.service.IScheduleService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:04
 * @Description:
 */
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
    @PostMapping("/list")
    public Result<IPage<Schedule>> list(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestBody ScheduleQueryDTO queryDTO) {

        // 设置当前用户ID
        if (queryDTO == null) {
            queryDTO = new ScheduleQueryDTO();
        }
        queryDTO.setUserId(getCurrentUserId());

        IPage<Schedule> page = scheduleService.pageSchedules(pageNum, pageSize, queryDTO);
        return Result.success(page);
    }

    /**
     * 根据日期查询日程列表
     */
    @GetMapping("/date")
    public Result<List<Schedule>> getByDate(
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate scheduleDate) {
        List<Schedule> schedules = scheduleService.getSchedulesByDate(scheduleDate, getCurrentUserId());
        return Result.success(schedules);
    }

    /**
     * 根据ID查询日程
     */
    @GetMapping("/{id}")
    public Result<Schedule> getById(@PathVariable Long id) {
        Schedule schedule = scheduleService.getScheduleById(id, getCurrentUserId());
        return Result.success(schedule);
    }

    /**
     * 创建日程
     */
    @PostMapping
    public Result<Long> create(@Valid @RequestBody ScheduleDTO scheduleDTO) {
        Long scheduleId = scheduleService.createSchedule(scheduleDTO, getCurrentUserId());
        return Result.success(scheduleId);
    }

    /**
     * 更新日程
     */
    @PutMapping
    public Result<Boolean> update(@Valid @RequestBody UpDataScheduleDTO upDataScheduleDTO) {
        boolean success = scheduleService.updateSchedule(upDataScheduleDTO, getCurrentUserId());
        return Result.success(success);
    }

    /**
     * 删除日程（逻辑删除）
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {
        boolean success = scheduleService.logicDeleteById(id, getCurrentUserId());
        return Result.success(success);
    }
}
