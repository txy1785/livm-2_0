package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import lombok.EqualsAndHashCode;
import java.math.BigDecimal;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 13:41
 * @Description: 财务账户实体类
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("finance_account")
public class FinanceAccount extends BaseEntity{

    /**
     * 用户ID（数据隔离）
     * - 确保用户只能访问自己的账户数据
     */
    @TableField("user_id")
    private Long userId;

    /**
     * 账户名称（如：招商银行储蓄卡）
     */
    @TableField("account_name")
    private String accountName;

    /**
     * 账户类型：1-银行卡，2-支付宝，3-微信，4-现金，5-其他
     * 为什么使用枚举值而不是字符串？
     * - 数据一致性更好
     * - 查询和统计更方便
     * - 前端可以用下拉框选择
     */
    @TableField("account_type")
    private Integer accountType;

    /**
     * 账户余额
     * 为什么使用 BigDecimal 而不是 Double？
     * - Double 有精度问题（如：0.1 + 0.2 != 0.3）
     * - 金额计算必须精确，使用 BigDecimal 可以避免精度丢失
     */
    @TableField("balance")
    private BigDecimal balance;

    /**
     * 备注
     */
    @TableField("remark")
    private String remark;

    /**
     * 排序
     */
    @TableField("sort")
    private Integer sort;

    /**
     * 是否默认账户：0-否，1-是
     * 数据库字段名按你当前表结构使用 is_default（注意拼写）
     */
    @TableField("is_default")
    private Integer isDefault;

}
