package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 13:52
 * @Description: 财务账户DTO（创建和更新）
 */
@Data
public class FinanceAccountCreateDTO {

    /**
     * 账户名称
     * @NotBlank：不能为空，且不能只包含空白字符
     * @Size：限制长度，防止数据库字段溢出
     */
    @NotBlank(message = "账户名称不能为空")
    @Size(max = 50, message = "账户名称长度不能超过50个字符")
    private String accountName;

    /**
     * 账户类型
     * @NotNull：不能为空
     */
    @NotNull(message = "账户类型不能为空")
    private Integer accountType;

    /**
     * 账户余额（创建时可选，默认为0）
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
     * 说明：前端可不传；后端会在“创建第一个账户”时自动设为默认账户
     */
    private Integer isDefault;
}
