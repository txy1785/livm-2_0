package com.yct.livm.ai.model;

/**
 * 分类项，供 getUserCategories 工具返回。
 *
 * @param id   分类ID
 * @param name 分类名称
 * @param type 分类类型（1-收入，2-支出）
 */
public record CategoryItem(Long id, String name, Integer type) {
}
