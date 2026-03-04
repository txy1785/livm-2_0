package com.yct.livm.common.model.vo;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 18:20
 * @Description: 今日任务视图对象
 *  用于聚合显示：今日截止 + 已逾期 + 进行中
 */
@Data
public class TodayTaskVO {
    private Long id;
    private String taskName;
    private String taskDesc;
    private Integer taskType; // 1-日常，2-工作，3-学习
    private Integer priority; // 1-高，2-中，3-低
    private Integer status; // 0-待办，1-进行中，2-已完成
    private LocalDateTime deadline; // 截止时间
    private LocalDateTime createTime;

    /**
     * 是否逾期（前端可根据此字段显示红色标签）
     * true-已逾期，false-未逾期
     */
    private Boolean overdue;

    /**
     * 是否有关联日程
     */
    private Boolean hasSchedule;

    /**
     * 任务类型名称（前端显示用）
     */
    private String taskTypeName;

    /**
     * 优先级名称（前端显示用）
     */
    private String priorityName;
}
