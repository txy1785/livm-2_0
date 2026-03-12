package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯模板（系统内置）
 */
@Data
@TableName("habit_template")
public class HabitTemplate extends BaseEntity {

    /**
     * 模板编码（early_sleep / early_wake）
     */
    @TableField("code")
    private String code;

    /**
     * 模板名称
     */
    @TableField("name")
    private String name;

    /**
     * 模板描述
     */
    @TableField("description")
    private String description;

    /**
     * 是否启用
     */
    @TableField("is_enabled")
    private Integer isEnabled;
}
