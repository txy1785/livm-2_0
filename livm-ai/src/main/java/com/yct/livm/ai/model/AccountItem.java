package com.yct.livm.ai.model;

/**
 * 账户项，供 getUserAccounts 工具返回。
 *
 * @param id   账户ID
 * @param name 账户名称
 * @param type 账户类型
 */
public record AccountItem(Long id, String name, Integer type) {
}
