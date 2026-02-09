package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * @Author: Gx
 * @Date: 2026/2/8
 * @Description: 体重记录更新DTO
 */
@Data
public class HealthWeightUpdateDTO {

    @NotNull(message = "记录ID不能为空")
    private Long id;

    /**
     * 记录日期
     */
    @NotNull(message = "记录日期不能为空")
    private LocalDate recordDate;

    /**
     * 体重（公斤）
     */
    @NotNull(message = "体重不能为空")
    @Positive(message = "体重必须大于0")
    private BigDecimal weight;

    /**
     * 体脂率（可选，百分比）
     */
    private BigDecimal bodyFatRate;

    /**
     * 备注
     */
    @Size(max = 500, message = "备注长度不能超过500个字符")
    private String remark;
}
