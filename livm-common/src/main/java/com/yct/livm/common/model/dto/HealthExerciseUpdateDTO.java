package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:27
 * @Description: 运动记录更新DTO
 */
@Data
public class HealthExerciseUpdateDTO {

    private Long id;

    private Long exerciseTypeId;

    private LocalDate exerciseDate;

    private LocalDateTime startTime;

    private LocalDateTime endTime;

    @Positive(message = "运动时长必须大于0")
    private Integer duration;

    @PositiveOrZero(message = "运动距离必须大于或等于0")
    private BigDecimal distance;

    @Positive(message = "消耗卡路里必须大于0")
    private Integer calories;

    @Positive(message = "平均心率必须大于0")
    private Integer heartRateAvg;

    @Positive(message = "最大心率必须大于0")
    private Integer heartRateMax;

    private String routeData;

    @Size(max = 500, message = "备注长度不能超过500个字符")
    private String remark;
}
