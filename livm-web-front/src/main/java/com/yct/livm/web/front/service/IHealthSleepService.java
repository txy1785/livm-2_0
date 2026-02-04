package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.HealthSleep;

import java.time.LocalDate;
import java.util.Map;

/**
 * 睡眠记录Service接口
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:30
 * @Description:
 */
public interface IHealthSleepService extends IService<HealthSleep> {

    /**
     * 分页查询睡眠记录
     *
     * @param page      分页对象
     * @param userId    用户ID
     * @param startDate 开始日期（可选，用于筛选 sleep_date >= startDate）
     * @param endDate   结束日期（可选，用于筛选 sleep_date <= endDate）
     * @return 分页结果
     */
    IPage<HealthSleep> pageSleepRecords(
            Page<HealthSleep> page,
            Long userId,
            LocalDate startDate,
            LocalDate endDate
    );

    /**
     * 创建睡眠记录
     *
     * @param sleep  睡眠记录信息（不包含 user_id 和 sleep_duration）
     * @param userId 用户ID（由后端获取）
     * @return 睡眠记录ID
     */
    Long createSleepRecord(HealthSleep sleep, Long userId);

    /**
     * 更新睡眠记录
     *
     * @param sleep  睡眠记录信息
     * @param userId 用户ID（用于权限校验）
     * @return 是否成功
     */
    boolean updateSleepRecord(HealthSleep sleep, Long userId);

    /**
     * 删除睡眠记录（逻辑删除）
     *
     * @param sleepId 睡眠记录ID
     * @param userId  用户ID（用于权限校验）
     * @return 是否成功
     */
    boolean deleteSleepRecord(Long sleepId, Long userId);

    /**
     * 根据ID获取睡眠记录
     *
     * @param sleepId 睡眠记录ID
     * @param userId  用户ID（用于权限校验）
     * @return 睡眠记录
     */
    HealthSleep getSleepRecordById(Long sleepId, Long userId);

    /**
     * 统计平均睡眠时长
     *
     * @param userId    用户ID
     * @param startDate 开始日期（可选）
     * @param endDate   结束日期（可选）
     * @return 平均睡眠时长（分钟）
     */
    Double getAverageSleepDuration(Long userId, LocalDate startDate, LocalDate endDate);

    /**
     * 统计睡眠记录数量
     *
     * @param userId    用户ID
     * @param startDate 开始日期（可选）
     * @param endDate   结束日期（可选）
     * @return 记录数量
     */
    Long countSleepRecords(Long userId, LocalDate startDate, LocalDate endDate);

    /**
     * 按日期统计睡眠时长（用于图表展示）
     *
     * @param userId    用户ID
     * @param startDate 开始日期
     * @param endDate   结束日期
     * @return Map<日期字符串, 睡眠时长 （ 分钟 ）>
     */
    Map<String, Integer> getSleepDurationByDate(Long userId, LocalDate startDate, LocalDate endDate);
}
