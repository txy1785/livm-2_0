package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:16
 * @Description: 睡眠记录创建DTO
 */
@Data
public class HealthSleepCreateDTO {

    /**
     * 睡眠日期
     */
    @NotNull(message = "睡眠日期不能为空")
    private LocalDate sleepDate;

    /**
     * 入睡时间
     */
    @NotNull(message = "入睡时间不能为空")
    private LocalDateTime bedtime;

    /**
     * 起床时间
     */
    @NotNull(message = "起床时间不能为空")
    private LocalDateTime wakeTime;

    /**
     * 睡眠质量评分：1-5分（可选）
     */
    private Integer qualityScore;

    /**
     * 备注
     */
    @Size(max = 500, message = "备注长度不能超过500个字符")
    private String remark;
}
