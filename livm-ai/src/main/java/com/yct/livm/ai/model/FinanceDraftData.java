package com.yct.livm.ai.model;

import java.math.BigDecimal;

/**
 * 财务记录草稿数据体，供 prepareFinanceRecordDraft 工具返回。
 *
 * @param recordType 记录类型：1-收入，2-支出
 * @param amount     金额（正数）
 * @param recordDate 记录日期，格式 YYYY-MM-DD
 * @param accountId  账户ID
 * @param categoryId 分类ID
 * @param remark     备注
 */
public record FinanceDraftData(
        Integer recordType,
        BigDecimal amount,
        String recordDate,
        Long accountId,
        Long categoryId,
        String remark
) {
}
