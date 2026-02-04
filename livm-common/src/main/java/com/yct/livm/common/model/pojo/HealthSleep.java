package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:04
 * @Description: 睡眠记录实体类
 */
@Data
@TableName("health_sleep")
public class HealthSleep extends BaseEntity{


    @TableField("user_id")
    private Long userId;

    /**
     * 睡眠日期
     * 为什么需要这个字段？
     * - 睡眠可能跨天（晚上11点睡，第二天7点起）
     * - 需要明确这是"哪一天"的睡眠，便于按日期查询和统计
     */
    @TableField("sleep_date")
    private LocalDate sleepDate;

    /**
     * 入睡时间
     */
    @TableField("bedtime")
    private LocalDateTime bedtime;

    /**
     * 起床时间
     */
    @TableField("wake_time")
    private LocalDateTime wakeTime;

    /**
     * 睡眠时长（分钟）
     * 为什么存储为分钟？
     * - 整数类型，计算更精确
     * - 避免浮点数精度问题
     */
    @TableField("sleep_duration")
    private Integer sleepDuration;

    /**
     * 睡眠质量评分：1-5分（可选）
     */
    @TableField("quality_score")
    private Integer qualityScore;

    /**
     * 备注
     */
    @TableField("remark")
    private String remark;
}
