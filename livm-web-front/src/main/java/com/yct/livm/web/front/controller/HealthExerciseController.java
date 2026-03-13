package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.dto.HealthExerciseCreateDTO;
import com.yct.livm.common.model.dto.HealthExerciseUpdateDTO;
import com.yct.livm.common.model.pojo.HealthExercise;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IHealthExerciseService;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.Map;

/**
 * 运动记录Controller
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 16:12
 * @Description:
 */
@RestController
@RequestMapping("/front/health/exercises")
public class HealthExerciseController {

    // 健康记录，后续又需要就启用


    @Autowired
    private IHealthExerciseService exerciseService;

    /**
     * 分页查询运动记录
     */
    @PostMapping("/page")
    public Result<IPage<HealthExercise>> pageExerciseRecords(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) Long exerciseTypeId,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Page<HealthExercise> page = new Page<>(pageNum, pageSize);
        IPage<HealthExercise> result = exerciseService.pageExerciseRecords(
                page, userId, exerciseTypeId, startDate, endDate
        );

        return Result.success(result);
    }

    /**
     * 获取运动记录详情
     */
    @GetMapping("/{id}")
    public Result<HealthExercise> getExerciseRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        HealthExercise exercise = exerciseService.getExerciseRecordById(id, userId);
        return Result.success(exercise);
    }

    /**
     * 创建运动记录
     */
    @PostMapping
    public Result<Long> createExerciseRecord(@Valid @RequestBody HealthExerciseCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();

        HealthExercise exercise = new HealthExercise();
        BeanUtils.copyProperties(dto, exercise);

        Long exerciseId = exerciseService.createExerciseRecord(exercise, userId);
        return Result.success(exerciseId);
    }

    /**
     * 更新运动记录
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateExerciseRecord(
            @PathVariable Long id,
            @Valid @RequestBody HealthExerciseUpdateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        HealthExercise exercise = new HealthExercise();
        BeanUtils.copyProperties(dto, exercise);
        exercise.setId(id);

        boolean success = exerciseService.updateExerciseRecord(exercise, userId);
        return Result.success(success);
    }

    /**
     * 删除运动记录
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteExerciseRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = exerciseService.deleteExerciseRecord(id, userId);
        return Result.success(success);
    }

    /**
     * 获取总运动时长
     */
    @GetMapping("/total-duration")
    public Result<Integer> getTotalExerciseDuration(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Integer total = exerciseService.getTotalExerciseDuration(userId, startDate, endDate);
        return Result.success(total);
    }

    /**
     * 获取总消耗卡路里
     */
    @GetMapping("/total-calories")
    public Result<Integer> getTotalCalories(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Integer total = exerciseService.getTotalCalories(userId, startDate, endDate);
        return Result.success(total);
    }

    /**
     * 按运动类型统计运动次数
     */
    @GetMapping("/count-by-type")
    public Result<Map<Long, Long>> getExerciseCountByType(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<Long, Long> result = exerciseService.getExerciseCountByType(userId, startDate, endDate);
        return Result.success(result);
    }

    /**
     * 按日期获取运动时长（用于图表展示）
     */
    @GetMapping("/duration-by-date")
    public Result<Map<String, Integer>> getExerciseDurationByDate(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<String, Integer> result = exerciseService.getExerciseDurationByDate(userId, startDate, endDate);
        return Result.success(result);
    }
}
