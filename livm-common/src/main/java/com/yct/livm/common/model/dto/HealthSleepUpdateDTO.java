package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:21
 * @Description: 睡眠记录更新DTO
 */
@Data
public class HealthSleepUpdateDTO {

    private Long id;

    private LocalDate sleepDate;

    private LocalDateTime bedtime;

    private LocalDateTime wakeTime;

    /**
     * 睡眠质量评分：1-5分
     */
    private Integer qualityScore;

    @Size(max = 500, message = "备注长度不能超过500个字符")
    private String remark;
}
