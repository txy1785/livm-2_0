package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.HealthExercise;

import java.time.LocalDate;
import java.util.Map;

/**
 *
 * 运动记录Service接口
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 15:10
 * @Description:
 */
public interface IHealthExerciseService extends IService<HealthExercise> {

    /**
     * 分页查询运动记录
     *
     * @param page 分页对象
     * @param userId 用户ID
     * @param exerciseTypeId 运动类型ID（可选）
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 分页结果
     */
    IPage<HealthExercise> pageExerciseRecords(
            Page<HealthExercise> page,
            Long userId,
            Long exerciseTypeId,
            LocalDate startDate,
            LocalDate endDate
    );

    /**
     * 创建运动记录
     *
     * @param exercise 运动记录信息
     * @param userId 用户ID
     * @return 运动记录ID
     */
    Long createExerciseRecord(HealthExercise exercise, Long userId);

    /**
     * 更新运动记录
     *
     * @param exercise 运动记录信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean updateExerciseRecord(HealthExercise exercise, Long userId);

    /**
     * 删除运动记录（逻辑删除）
     *
     * @param exerciseId 运动记录ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean deleteExerciseRecord(Long exerciseId, Long userId);

    /**
     * 根据ID获取运动记录
     *
     * @param exerciseId 运动记录ID
     * @param userId 用户ID
     * @return 运动记录
     */
    HealthExercise getExerciseRecordById(Long exerciseId, Long userId);

    /**
     * 统计总运动时长
     *
     * @param userId 用户ID
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 总运动时长（分钟）
     */
    Integer getTotalExerciseDuration(Long userId, LocalDate startDate, LocalDate endDate);

    /**
     * 统计总消耗卡路里
     *
     * @param userId 用户ID
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 总消耗卡路里
     */
    Integer getTotalCalories(Long userId, LocalDate startDate, LocalDate endDate);

    /**
     * 按运动类型统计运动次数
     *
     * @param userId 用户ID
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return Map<运动类型ID, 运动次数>
     */
    Map<Long, Long> getExerciseCountByType(Long userId, LocalDate startDate, LocalDate endDate);

    /**
     * 按日期统计运动时长（用于图表展示）
     *
     * @param userId 用户ID
     * @param startDate 开始日期
     * @param endDate 结束日期
     * @return Map<日期字符串, 运动时长（分钟）>
     */
    Map<String, Integer> getExerciseDurationByDate(Long userId, LocalDate startDate, LocalDate endDate);
}
