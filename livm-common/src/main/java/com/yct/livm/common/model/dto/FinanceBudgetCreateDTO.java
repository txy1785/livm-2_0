package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.Data;

import java.math.BigDecimal;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 14:01
 * @Description: 财务预算DTO（创建和更新）
 */
@Data
public class FinanceBudgetCreateDTO {

    /**
     * 分类ID（可选，NULL表示总预算）
     */
    private Long categoryId;

    /**
     * 预算类型：1-月度，2-年度
     */
    @NotNull(message = "预算类型不能为空")
    private Integer budgetType;

    /**
     * 预算金额
     */
    @NotNull(message = "预算金额不能为空")
    @Positive(message = "预算金额必须大于0")
    private BigDecimal budgetAmount;

    /**
     * 预算年份
     */
    @NotNull(message = "预算年份不能为空")
    private Integer budgetYear;

    /**
     * 预算月份（年度预算时为NULL）
     */
    private Integer budgetMonth;
}
