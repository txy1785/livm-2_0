package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯更新DTO
 */
@Data
public class HabitUpdateDTO {

    private Long id;

    // @NotBlank(message = "习惯名称不能为空")
    @Size(max = 64, message = "习惯名称长度不能超过64个字符")
    private String name;

    @NotNull(message = "习惯类型不能为空")
    private Integer habitType;

    private Integer targetValue;

    @Size(max = 16, message = "单位长度不能超过16个字符")
    private String unit;

    private Integer isEnabled;
}
