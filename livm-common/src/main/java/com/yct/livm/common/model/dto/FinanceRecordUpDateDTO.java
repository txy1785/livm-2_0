package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 17:29
 * @Description:
 */
@Data
public class FinanceRecordUpDateDTO {

    @NotNull(message = "财务记录主键ID不能为空")
    private Long id;
    /**
     * 账户ID
     */
    private Long accountId;

    /**
     * 分类ID
     */
    private Long categoryId;

    /**
     * 记录类型：1-收入，2-支出
     */
    private Integer recordType;

    /**
     * 金额
     * @Positive：必须是正数
     */
    @Positive(message = "金额必须大于0")
    private BigDecimal amount;

    /**
     * 记录日期
     */
    private LocalDate recordDate;

    /**
     * 备注
     */
    @Size(max = 500, message = "备注长度不能超过500个字符")
    private String remark;
}
