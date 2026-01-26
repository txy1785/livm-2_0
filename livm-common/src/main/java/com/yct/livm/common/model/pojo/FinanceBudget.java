package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 13:51
 * @Description: 财务预算实体类
 */
@Data
@TableName("finance_budget")
public class FinanceBudget extends BaseEntity {

    @TableField("user_id")
    private Long userId;

    /**
     * 分类ID（NULL表示总预算）
     * 为什么可以为 NULL？
     * - 支持总预算（不按分类）和分类预算两种模式
     * - 用户可能只想设置总预算，不想细分
     */
    @TableField("category_id")
    private Long categoryId;

    /**
     * 预算类型：1-月度，2-年度
     */
    @TableField("budget_type")
    private Integer budgetType;

    /**
     * 预算金额
     */
    @TableField("budget_amount")
    private BigDecimal budgetAmount;

    /**
     * 预算年份
     */
    @TableField("budget_year")
    private Integer budgetYear;

    /**
     * 预算月份（年度预算时为NULL）
     */
    @TableField("budget_month")
    private Integer budgetMonth;

}
