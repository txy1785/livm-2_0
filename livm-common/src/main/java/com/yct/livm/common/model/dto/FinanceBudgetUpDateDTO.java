package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

import java.math.BigDecimal;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 18:31
 * @Description:
 */
@Data
public class FinanceBudgetUpDateDTO {

    private Long id;

    /**
     * 分类ID（可选，NULL表示总预算）
     */
    private Long categoryId;

    /**
     * 预算类型：1-月度，2-年度
     */
    private Integer budgetType;

    /**
     * 预算金额
     */
    @Positive(message = "预算金额必须大于0")
    private BigDecimal budgetAmount;

    /**
     * 预算年份
     */
    @Min(value = 1, message = "预算年份必须大于0")
    private Integer budgetYear;

    /**
     * 预算月份（年度预算时为NULL）
     */
    @Min(value = 1, message = "月份不能小于1")
    @Max(value = 12, message = "月份不能大于12")
    private Integer budgetMonth;
}
