package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 用户习惯
 */
@Data
@TableName("habit")
public class Habit extends BaseEntity {

    @TableField("user_id")
    private Long userId;

    @TableField("template_id")
    private Long templateId;

    @TableField("name")
    private String name;

    /**
     * 习惯类型：1=时长打卡 2=次数打卡
     */
    @TableField("habit_type")
    private Integer habitType;

    @TableField("is_enabled")
    private Integer isEnabled;

    /**
     * 目标数值（时长/次数）
     */
    @TableField("target_value")
    private Integer targetValue;

    /**
     * 单位：minute/hour/times
     */
    @TableField("unit")
    private String unit;

    /**
     * 累计完成次数
     */
    @TableField("total_count")
    private Integer totalCount;
}
