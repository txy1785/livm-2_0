package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:22
 * @Description: 运动记录创建DTO
 */
@Data
public class HealthExerciseCreateDTO {

    /**
     * 运动类型ID
     */
    @NotNull(message = "运动类型不能为空")
    private Long exerciseTypeId;

    /**
     * 运动日期
     */
    @NotNull(message = "运动日期不能为空")
    private LocalDate exerciseDate;

    /**
     * 开始时间（可选）
     */
    private LocalDateTime startTime;

    /**
     * 结束时间（可选）
     */
    private LocalDateTime endTime;

    /**
     * 运动时长（分钟）
     * 为什么可选？
     * - 可以通过 startTime 和 endTime 计算
     * - 也可以直接输入
     */
    @Positive(message = "运动时长必须大于0")
    private Integer duration;

    /**
     * 运动距离（公里）
     */
    @PositiveOrZero(message = "运动距离必须大于或等于0")
    private BigDecimal distance;

    /**
     * 消耗卡路里
     */
    @Positive(message = "消耗卡路里必须大于0")
    private Integer calories;

    /**
     * 平均心率
     */
    @Positive(message = "平均心率必须大于0")
    private Integer heartRateAvg;

    /**
     * 最大心率
     */
    @Positive(message = "最大心率必须大于0")
    private Integer heartRateMax;

    /**
     * 运动轨迹（JSON格式）
     */
    private String routeData;

    /**
     * 备注
     */
    @Size(max = 500, message = "备注长度不能超过500个字符")
    private String remark;
}
