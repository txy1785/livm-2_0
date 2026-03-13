package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IHealthExerciseService;
import com.yct.livm.web.front.service.IHealthSleepService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;

/**
 * 健康报告Controller
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 17:43
 * @Description:
 */

@RestController
@RequestMapping("/front/health/reports")
public class HealthReportController {

    // 健康记录，后续又需要就启用


    @Autowired
    private IHealthSleepService sleepService;

    @Autowired
    private IHealthExerciseService exerciseService;

    /**
     * 获取健康报告汇总数据
     *
     * 为什么提供汇总接口？
     * - 前端仪表盘需要多个统计数据
     * - 一次请求获取所有数据，减少请求次数
     * - 提高前端加载速度
     */
    @GetMapping("/summary")
    public Result<Map<String, Object>> getSummary(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        // 如果没有指定日期，默认使用本月
        if (startDate == null) {
            startDate = LocalDate.now().withDayOfMonth(1);  // 本月第一天
        }
        if (endDate == null) {
            endDate = LocalDate.now();  // 今天
        }

        // 睡眠统计
        Double averageSleepDuration = sleepService.getAverageSleepDuration(userId, startDate, endDate);
        Long sleepRecordCount = sleepService.countSleepRecords(userId, startDate, endDate);

        // 运动统计
        Integer totalExerciseDuration = exerciseService.getTotalExerciseDuration(userId, startDate, endDate);
        Integer totalCalories = exerciseService.getTotalCalories(userId, startDate, endDate);
        Map<Long, Long> exerciseCountByType = exerciseService.getExerciseCountByType(userId, startDate, endDate);

        // 组装返回数据
        Map<String, Object> result = new HashMap<>();
        result.put("averageSleepDuration", averageSleepDuration);
        result.put("sleepRecordCount", sleepRecordCount);
        result.put("totalExerciseDuration", totalExerciseDuration);
        result.put("totalCalories", totalCalories);
        result.put("exerciseCountByType", exerciseCountByType);
        result.put("startDate", startDate);
        result.put("endDate", endDate);

        return Result.success(result);
    }
}
