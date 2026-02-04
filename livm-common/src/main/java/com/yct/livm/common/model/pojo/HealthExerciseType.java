package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:13
 * @Description: 运动类型实体类
 */
@Data
@TableName("health_exercise_type")
public class HealthExerciseType extends BaseEntity{

    /**
     * 运动类型名称（如：跑步、游泳、骑行）
     */
    @TableField("type_name")
    private String typeName;

    /**
     * 单位（如：公里、米、分钟）
     */
    @TableField("unit")
    private String unit;

    /**
     * 图标（用于前端展示）
     */
    @TableField("icon")
    private String icon;

    @TableField("sort")
    private Integer sort;
}
