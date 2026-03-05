package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 14:54
 * @Description:
 */
@Data
public class FinanceAccountUpDateDTO {

    // @NotNull(message = "账户ID不能为空")
    private Long id;
    /**
     * 账户名称
     */
    @Size(max = 50, message = "账户名称长度不能超过50个字符")
    private String accountName;

    /**
     * 账户类型
     */
    private Integer accountType;

    /**
     * 账户余额
     */
    private BigDecimal balance;

    /**
     * 备注
     */
    @Size(max = 200, message = "备注长度不能超过200个字符")
    private String remark;

    /**
     * 排序
     */
    private Integer sort;

    /**
     * 是否默认账户：0-否，1-是
     * 说明：当设置为 1 时，需要确保同一用户只有一个默认账户
     */
    private Integer isDefault;
}
