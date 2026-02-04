package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.dto.HealthSleepCreateDTO;
import com.yct.livm.common.model.dto.HealthSleepUpdateDTO;
import com.yct.livm.common.model.pojo.HealthSleep;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IHealthSleepService;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.Map;

/**
 * 睡眠记录Controller
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 15:18
 * @Description:
 */
@RestController
@RequestMapping("/front/health/sleep")
public class HealthSleepController {

    @Autowired
    private IHealthSleepService sleepService;

    /**
     * 分页查询睡眠记录
     */
    @PostMapping("/page")
    public Result<IPage<HealthSleep>> pageSleepRecords(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Page<HealthSleep> page = new Page<>(pageNum, pageSize);
        IPage<HealthSleep> result = sleepService.pageSleepRecords(
                page, userId, startDate, endDate
        );

        return Result.success(result);
    }

    /**
     * 获取睡眠记录详情
     */
    @GetMapping("/{id}")
    public Result<HealthSleep> getSleepRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        HealthSleep sleep = sleepService.getSleepRecordById(id, userId);
        return Result.success(sleep);
    }

    /**
     * 创建睡眠记录
     */
    @PostMapping
    public Result<Long> createSleepRecord(@Valid @RequestBody HealthSleepCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();

        HealthSleep sleep = new HealthSleep();
        BeanUtils.copyProperties(dto, sleep);

        Long sleepId = sleepService.createSleepRecord(sleep, userId);
        return Result.success(sleepId);
    }

    /**
     * 更新睡眠记录
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateSleepRecord(
            @PathVariable Long id,
            @Valid @RequestBody HealthSleepUpdateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        HealthSleep sleep = new HealthSleep();
        BeanUtils.copyProperties(dto, sleep);
        sleep.setId(id);

        boolean success = sleepService.updateSleepRecord(sleep, userId);
        return Result.success(success);
    }

    /**
     * 删除睡眠记录
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteSleepRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = sleepService.deleteSleepRecord(id, userId);
        return Result.success(success);
    }

    /**
     * 获取平均睡眠时长
     */
    @GetMapping("/average-duration")
    public Result<Double> getAverageSleepDuration(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Double average = sleepService.getAverageSleepDuration(userId, startDate, endDate);
        return Result.success(average);
    }

    /**
     * 获取睡眠记录数量
     */
    @GetMapping("/count")
    public Result<Long> countSleepRecords(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Long count = sleepService.countSleepRecords(userId, startDate, endDate);
        return Result.success(count);
    }

    /**
     * 按日期获取睡眠时长（用于图表展示）
     */
    @GetMapping("/duration-by-date")
    public Result<Map<String, Integer>> getSleepDurationByDate(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<String, Integer> result = sleepService.getSleepDurationByDate(userId, startDate, endDate);
        return Result.success(result);
    }
}
