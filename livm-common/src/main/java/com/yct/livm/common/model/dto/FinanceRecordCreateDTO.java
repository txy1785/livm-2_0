package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 13:57
 * @Description: 财务记录DTO（创建和更新）
 */
@Data
public class FinanceRecordCreateDTO {

    /**
     * 账户ID
     */
    @NotNull(message = "账户不能为空")
    private Long accountId;

    /**
     * 分类ID
     */
    @NotNull(message = "分类不能为空")
    private Long categoryId;

    /**
     * 记录类型：1-收入，2-支出
     */
    @NotNull(message = "记录类型不能为空")
    private Integer recordType;

    /**
     * 金额
     * @Positive：必须是正数
     */
    @NotNull(message = "金额不能为空")
    @Positive(message = "金额必须大于0")
    private BigDecimal amount;

    /**
     * 记录日期
     */
    @NotNull(message = "记录日期不能为空")
    private LocalDate recordDate;

    /**
     * 备注
     */
    @Size(max = 500, message = "备注长度不能超过500个字符")
    private String remark;
}
