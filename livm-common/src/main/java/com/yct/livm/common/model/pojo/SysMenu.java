package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:56
 * @Description: 菜单实体类
 */

@Data
@TableName("sys_menu")
public class SysMenu extends BaseEntity{


    @TableField("parent_id")
    private Long parentId; // 父菜单ID，0表示顶级菜单

    @TableField("menu_name")
    private String menuName;

    /**
     * 菜单类型：0-目录，1-菜单，2-按钮
     */
    @TableField("menu_type")
    private Integer menuType;

    /**
     * 菜单编码
     */
    @TableField("menu_code")
    private String menuCode;

    /**
     * 路由路径
     */
    @TableField("path")
    private String path;

    /**
     * 组件路径
     */
    @TableField("component")
    private String component;

    @TableField("icon")
    private String icon;

    @TableField("sort")
    private Integer sort;

    /**
     * 是否显示：0-隐藏，1-显示
     */
    @TableField("visible")
    private Integer visible;

    @TableField("status")
    private Integer status; // 0-禁用，1-启用


    // 非数据库字段：子菜单列表（用于树形结构）
    @TableField(exist = false)
    private List<SysMenu> children;
}
