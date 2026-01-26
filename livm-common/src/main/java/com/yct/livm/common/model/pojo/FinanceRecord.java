package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 13:45
 * @Description: 财务记录实体类
 */
@Data
@TableName("finance_record")
public class FinanceRecord extends BaseEntity {


    @TableField("user_id")
    private Long userId;

    /**
     * 账户ID
     */
    @TableField("account_id")
    private Long accountId;

    /**
     * 分类ID
     */
    @TableField("category_id")
    private Long categoryId;

    /**
     * 记录类型：1-收入，2-支出
     * 为什么冗余存储？
     * - 查询性能：直接按类型筛选，不需要关联分类表
     * - 数据校验：可以校验记录类型与分类类型是否一致
     */
    @TableField("record_type")
    private Integer recordType;

    /**
     * 金额（正数）
     * 为什么统一存储为正数？
     * - 简化计算逻辑
     * - 通过 record_type 区分收入/支出
     * - 避免负数带来的计算错误
     */
    @TableField("amount")
    private BigDecimal amount;

    /**
     * 记录日期
     * 为什么使用 LocalDate 而不是 LocalDateTime？
     * - 财务统计通常按天、按月、按年
     * - 日期类型查询和统计更高效
     * - 前端日期选择器通常只需要日期
     */
    @TableField("record_date")
    private LocalDate recordDate;

    /**
     * 备注
     */
    @TableField("remark")
    private String remark;

}
