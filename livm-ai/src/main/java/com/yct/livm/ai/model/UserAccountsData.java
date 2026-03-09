package com.yct.livm.ai.model;

import java.util.List;

/**
 * 用户账户列表数据，供 getUserAccounts 工具返回。
 *
 * @param accounts 账户列表
 */
public record UserAccountsData(List<AccountItem> accounts) {
}
