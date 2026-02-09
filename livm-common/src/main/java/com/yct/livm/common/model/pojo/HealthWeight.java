package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * @Author: Gx
 * @Date: 2026/2/8
 * @Description: 体重记录实体类
 */
@Data
@TableName("health_weight")
public class HealthWeight extends BaseEntity {

    /**
     * 用户ID
     */
    @TableField("user_id")
    private Long userId;

    /**
     * 记录日期
     */
    @TableField("record_date")
    private LocalDate recordDate;

    /**
     * 体重（公斤）
     */
    @TableField("weight")
    private BigDecimal weight;

    /**
     * 体脂率（可选，百分比）
     */
    @TableField("body_fat_rate")
    private BigDecimal bodyFatRate;

    /**
     * 备注
     */
    @TableField("remark")
    private String remark;
}
