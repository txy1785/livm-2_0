package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/15 - 01 - 15 - 18:10
 * @Description: 菜单数据传输对象
 */
@Data
public class MenuDTO {

    private Long id;

    private Long parentId; // 父菜单ID，0表示顶级菜单

    @NotBlank(message = "菜单名称不能为空")
    @Size(max = 50, message = "菜单名称长度不能超过50个字符")
    private String menuName;

    @NotNull(message = "菜单类型不能为空")
    private Integer menuType; // 0-目录，1-菜单，2-按钮

    @Size(max = 50, message = "菜单编码长度不能超过50个字符")
    private String menuCode;

    @Size(max = 200, message = "路由路径长度不能超过200个字符")
    private String path;

    @Size(max = 200, message = "组件路径长度不能超过200个字符")
    private String component;

    @Size(max = 100, message = "图标长度不能超过100个字符")
    private String icon;

    private Integer sort;

    private Integer visible; // 0-隐藏，1-显示

    private Integer status; // 0-禁用，1-启用
}
