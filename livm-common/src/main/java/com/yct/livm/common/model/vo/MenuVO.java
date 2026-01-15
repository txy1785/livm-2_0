package com.yct.livm.common.model.vo;

import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/15 - 01 - 15 - 18:12
 * @Description: 菜单视图对象（用于返回树形结构）
 */
@Data
public class MenuVO {

    private Long id;

    private Long parentId;

    private String menuName;

    private Integer menuType;

    private String menuCode;

    private String path;

    private String component;

    private String icon;

    private Integer sort;

    private Integer visible;

    private Integer status;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    // 子菜单列表
    private List<MenuVO> children;
}
