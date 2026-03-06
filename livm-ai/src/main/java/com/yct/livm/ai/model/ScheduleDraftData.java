package com.yct.livm.ai.model;

/**
 * 日程草稿数据体，供 prepareScheduleDraft 工具返回。
 */
public record ScheduleDraftData(
        String title,
        String scheduleDate,
        String startTime,
        String endTime
) {
}
