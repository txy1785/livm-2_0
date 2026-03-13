package com.yct.livm.ai.model;

import lombok.Builder;
import lombok.Data;

/**
 * AI 任务草稿数据：用于前端确认卡片渲染。
 */
@Data
@Builder
public class TaskDraftData {

    /**
     * 任务名称
     */
    private String taskName;

    /**
     * 任务描述
     */
    private String taskDesc;

    /**
     * 任务类型：1-日常，2-工作，3-学习
     */
    private Integer taskType;

    /**
     * 优先级：1-高，2-中，3-低
     */
    private Integer priority;

    /**
     * 截止时间（ISO 字符串）
     */
    private String deadline;

    /**
     * 是否今日待办
     */
    private boolean today;
}
