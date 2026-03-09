package com.yct.livm.ai.model;

import java.util.List;

/**
 * 用户分类列表数据，供 getUserCategories 工具返回。
 *
 * @param categories 分类列表
 */
public record UserCategoriesData(List<CategoryItem> categories) {
}
