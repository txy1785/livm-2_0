package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.HealthWeight;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Map;

/**
 * @Author: Gx
 * @Date: 2026/2/8
 * @Description: 体重记录Service接口
 */
public interface IHealthWeightService extends IService<HealthWeight> {

    /**
     * 分页查询体重记录
     */
    IPage<HealthWeight> pageWeightRecords(Page<HealthWeight> page, Long userId, LocalDate startDate, LocalDate endDate);

    /**
     * 根据ID获取体重记录
     */
    HealthWeight getWeightRecordById(Long id, Long userId);

    /**
     * 创建体重记录
     */
    Long createWeightRecord(HealthWeight weight, Long userId);

    /**
     * 更新体重记录
     */
    boolean updateWeightRecord(HealthWeight weight, Long userId);

    /**
     * 删除体重记录
     */
    boolean deleteWeightRecord(Long id, Long userId);

    /**
     * 获取最新体重
     */
    BigDecimal getLatestWeight(Long userId);

    /**
     * 获取平均体重
     */
    BigDecimal getAverageWeight(Long userId, LocalDate startDate, LocalDate endDate);

    /**
     * 获取体重变化趋势（按日期）
     */
    Map<String, BigDecimal> getWeightTrendByDate(Long userId, LocalDate startDate, LocalDate endDate);

    /**
     * 获取体重目标进度
     */
    Map<String, Object> getWeightGoalProgress(Long userId, BigDecimal targetWeight);
}
