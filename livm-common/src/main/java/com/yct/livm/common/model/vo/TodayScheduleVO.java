package com.yct.livm.common.model.vo;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 今日日程VO
 */
@Data
public class TodayScheduleVO {
    
    private Long id;
    
    private String title;
    
    private String content;
    
    private LocalDateTime startTime;
    
    private LocalDateTime endTime;
    
    private String location;
    
    /**
     * 事件类型：1-独立事件，2-待办执行
     */
    private Integer eventType;
    
    /**
     * 关联的待办ID
     */
    private Long taskId;
    
    /**
     * 关联的待办名称（如果有）
     */
    private String taskName;
    
    /**
     * 是否已过期
     */
    private Boolean isPast;
}
