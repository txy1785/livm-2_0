package com.yct.livm.common.model.vo;

import lombok.Data;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/23 - 01 - 23 - 16:45
 * @Description: 仪表盘汇总视图对象
 */
@Data
public class DashboardSummaryVO {

    /**
     * 待办任务数（status = 0）
     */
    private Long pendingTaskCount;

    /**
     * 逾期任务数（end_time < 当前时间 且 status != 2）
     */
    private Long overdueTaskCount;

    /**
     * 今日日程数（start_time 在今天范围内）
     */
    private Long todayScheduleCount;

    /**
     * 笔记总数
     */
    private Long noteCount;

    /**
     * 最近编辑的5篇笔记
     */
    private List<RecentNoteVO> recentNotes;
}
