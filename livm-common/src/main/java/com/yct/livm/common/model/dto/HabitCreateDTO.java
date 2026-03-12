package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯创建DTO
 */
@Data
public class HabitCreateDTO {

    /**
     * 模板ID（早睡/早起）可选
     */
    private Long templateId;

    @NotBlank(message = "习惯名称不能为空")
    @Size(max = 64, message = "习惯名称长度不能超过64个字符")
    private String name;

    /**
     * 1=时长打卡 2=次数打卡
     */
    @NotNull(message = "习惯类型不能为空")
    private Integer habitType;

    /**
     * 目标数值（分钟/次数）可选
     */
    private Integer targetValue;

    /**
     * minute/hour/times
     */
    @Size(max = 16, message = "单位长度不能超过16个字符")
    private String unit;

    /**
     * 是否启用
     */
    private Integer isEnabled;
}
