package com.yct.livm.common.model.vo;

import lombok.Data;

import java.util.List;

/**
 * 今日概览VO
 * 聚合展示今日待办、今日日程、已逾期待办等信息
 */
@Data
public class TodayOverviewVO {

    /**
     * 今日待办列表
     */
    private List<TodayTaskVO> todayTasks;

    /**
     * 今日日程列表
     */
    private List<TodayScheduleVO> todaySchedules;

    /**
     * 已逾期待办列表
     */
    private List<TodayTaskVO> overdueTasks;

    /**
     * 统计信息
     */
    private TodayStatistics statistics;
}
