package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:14
 * @Description: 运动记录实体类
 */
@Data
@TableName("health_exercise")
public class HealthExercise extends BaseEntity {

    @TableField("user_id")
    private Long userId;

    /**
     * 运动类型ID
     */
    @TableField("exercise_type_id")
    private Long exerciseTypeId;

    /**
     * 运动日期
     */
    @TableField("exercise_date")
    private LocalDate exerciseDate;

    /**
     * 开始时间（可选）
     */
    @TableField("start_time")
    private LocalDateTime startTime;

    /**
     * 结束时间（可选）
     */
    @TableField("end_time")
    private LocalDateTime endTime;

    /**
     * 运动时长（分钟）
     */
    @TableField("duration")
    private Integer duration;

    /**
     * 运动距离（公里）
     * 为什么使用 BigDecimal？
     * - 距离可能有小数（如：5.5公里）
     * - 使用 BigDecimal 保证精度
     */
    @TableField("distance")
    private BigDecimal distance;

    /**
     * 消耗卡路里
     */
    @TableField("calories")
    private Integer calories;

    /**
     * 平均心率
     */
    @TableField("heart_rate_avg")
    private Integer heartRateAvg;

    /**
     * 最大心率
     */
    @TableField("heart_rate_max")
    private Integer heartRateMax;

    /**
     * 运动轨迹（JSON格式）
     * 为什么使用 String？
     * - 存储 JSON 字符串
     * - 前端可以解析为对象
     */
    @TableField("route_data")
    private String routeData;

    /**
     * 备注
     */
    @TableField("remark")
    private String remark;

}
