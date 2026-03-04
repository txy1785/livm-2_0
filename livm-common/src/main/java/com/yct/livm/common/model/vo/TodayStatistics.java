package com.yct.livm.common.model.vo;

import lombok.Data;

/**
 * 今日统计VO
 */
@Data
public class TodayStatistics {
    
    /**
     * 今日待办总数
     */
    private Integer totalTasks;
    
    /**
     * 已完成待办数
     */
    private Integer completedTasks;
    
    /**
     * 今日日程总数
     */
    private Integer totalSchedules;
    
    /**
     * 已过期日程数
     */
    private Integer pastSchedules;
    
    /**
     * 已逾期待办数
     */
    private Integer overdueCount;
    
    /**
     * 待办完成率
     */
    private Double completionRate;
}
