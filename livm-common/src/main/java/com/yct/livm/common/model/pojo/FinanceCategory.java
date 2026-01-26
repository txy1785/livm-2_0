package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 13:43
 * @Description: 财务分类实体类
 */
@Data
@TableName("finance_category")
public class FinanceCategory extends BaseEntity {

    @TableField("user_id")
    private Long userId;

    /**
     * 分类名称（如：工资、餐饮、交通）
     */
    @TableField("category_name")
    private String categoryName;

    /**
     * 分类类型：1-收入，2-支出
     */
    @TableField("category_type")
    private Integer categoryType;

    /**
     * 图标（可选，用于前端展示）
     * 为什么可选？
     * - 不是所有用户都需要图标
     * - 可以后续扩展，不影响现有功能
     */
    @TableField("icon")
    private String icon;

    /**
     * 颜色（可选，用于前端展示）
     */
    @TableField("color")
    private String color;

    @TableField("sort")
    private Integer sort;

}
