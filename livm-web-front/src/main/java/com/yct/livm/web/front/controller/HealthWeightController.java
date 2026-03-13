package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.dto.HealthWeightCreateDTO;
import com.yct.livm.common.model.dto.HealthWeightUpdateDTO;
import com.yct.livm.common.model.pojo.HealthWeight;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IHealthWeightService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Map;

/**
 * 体重记录Controller
 *
 * @Author: Gx
 * @Date: 2026/2/8
 * @Description:
 */
@Tag(name = "体重记录", description = "体重记录相关接口")
@RestController
@RequestMapping("/front/health/weight")
public class HealthWeightController {

    // 健康记录，后续又需要就启用


    @Autowired
    private IHealthWeightService weightService;

    /**
     * 分页查询体重记录
     */
    @Operation(summary = "分页查询体重记录", description = "支持按日期范围查询")
    @PostMapping("/page")
    public Result<IPage<HealthWeight>> pageWeightRecords(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Page<HealthWeight> page = new Page<>(pageNum, pageSize);
        IPage<HealthWeight> result = weightService.pageWeightRecords(
                page, userId, startDate, endDate
        );

        return Result.success(result);
    }

    /**
     * 获取体重记录详情
     */
    @Operation(summary = "获取体重记录详情", description = "根据ID获取体重记录详细信息")
    @GetMapping("/{id}")
    public Result<HealthWeight> getWeightRecord(
            @Parameter(description = "体重记录ID")
            @PathVariable Long id
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        HealthWeight weight = weightService.getWeightRecordById(id, userId);
        return Result.success(weight);
    }

    /**
     * 创建体重记录
     */
    @Operation(summary = "创建体重记录", description = "创建新的体重记录")
    @PostMapping
    public Result<Long> createWeightRecord(@Valid @RequestBody HealthWeightCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();

        HealthWeight weight = new HealthWeight();
        BeanUtils.copyProperties(dto, weight);

        Long weightId = weightService.createWeightRecord(weight, userId);
        return Result.success(weightId);
    }

    /**
     * 更新体重记录
     */
    @Operation(summary = "更新体重记录", description = "更新现有体重记录信息")
    @PutMapping("/{id}")
    public Result<Boolean> updateWeightRecord(
            @Parameter(description = "体重记录ID")
            @PathVariable Long id,
            @Valid @RequestBody HealthWeightUpdateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        HealthWeight weight = new HealthWeight();
        BeanUtils.copyProperties(dto, weight);
        weight.setId(id);

        boolean success = weightService.updateWeightRecord(weight, userId);
        return Result.success(success);
    }

    /**
     * 删除体重记录
     */
    @Operation(summary = "删除体重记录", description = "删除体重记录")
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteWeightRecord(
            @Parameter(description = "体重记录ID")
            @PathVariable Long id
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = weightService.deleteWeightRecord(id, userId);
        return Result.success(success);
    }

    /**
     * 获取最新体重
     */
    @Operation(summary = "获取最新体重", description = "获取用户最新的体重记录")
    @GetMapping("/latest")
    public Result<BigDecimal> getLatestWeight() {
        Long userId = SecurityUtils.requireCurrentUserId();
        BigDecimal weight = weightService.getLatestWeight(userId);
        return Result.success(weight);
    }

    /**
     * 获取平均体重
     */
    @Operation(summary = "获取平均体重", description = "获取指定日期范围内的平均体重")
    @GetMapping("/average")
    public Result<BigDecimal> getAverageWeight(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        BigDecimal average = weightService.getAverageWeight(userId, startDate, endDate);
        return Result.success(average);
    }

    /**
     * 获取体重变化趋势（按日期）
     */
    @Operation(summary = "获取体重趋势", description = "获取体重变化趋势数据，用于图表展示")
    @GetMapping("/trend")
    public Result<Map<String, BigDecimal>> getWeightTrend(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<String, BigDecimal> trend = weightService.getWeightTrendByDate(userId, startDate, endDate);
        return Result.success(trend);
    }

    /**
     * 获取体重目标进度
     */
    @Operation(summary = "获取体重目标进度", description = "计算当前体重与目标体重的差距和进度")
    @GetMapping("/goal-progress")
    public Result<Map<String, Object>> getWeightGoalProgress(
            @RequestParam BigDecimal targetWeight
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<String, Object> progress = weightService.getWeightGoalProgress(userId, targetWeight);
        return Result.success(progress);
    }
}
