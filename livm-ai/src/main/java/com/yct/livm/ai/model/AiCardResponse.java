package com.yct.livm.ai.model;

/**
 * AI 卡片响应通用结构，用于工具返回前端可识别的指令对象。
 *
 * @param action 指令类型，如 SHOW_SCHEDULE_CARD、SHOW_FINANCE_RECORD_CARD
 * @param data   卡片数据体
 */
public record AiCardResponse<T>(String action, T data) {
}
