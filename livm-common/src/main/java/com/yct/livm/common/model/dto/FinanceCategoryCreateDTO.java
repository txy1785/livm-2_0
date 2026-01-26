package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 13:56
 * @Description: 财务分类DTO（创建）
 */

@Data
public class FinanceCategoryCreateDTO {

    @NotBlank(message = "分类名称不能为空")
    @Size(max = 50, message = "分类名称长度不能超过50个字符")
    private String categoryName;

    @NotNull(message = "分类类型不能为空")
    private Integer categoryType;

    @Size(max = 50, message = "图标长度不能超过50个字符")
    private String icon;

    @Size(max = 20, message = "颜色长度不能超过20个字符")
    private String color;

    private Integer sort;
}
