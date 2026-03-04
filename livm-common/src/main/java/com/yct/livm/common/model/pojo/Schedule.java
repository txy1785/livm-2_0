package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:56
 * @Description: 日历实体类（原日程）
 * 定位：特定时间发生的事情，关注时间占用、地点、提醒
 * 时间属性：开始时间 + 结束时间（时间段）
 */
@Data
@TableName("schedule")
public class Schedule extends BaseEntity{

    /**
     * 日程标题
     */
    @TableField("title")
    private String title;

    /**
     * 日程内容
     */
    @TableField("content")
    private String content;

    @TableField("start_time")
    private LocalDateTime startTime; // 开始时间

    @TableField("end_time")
    private LocalDateTime endTime; // 结束时间

    /**
     * 日程地点
     */
    @TableField("location")
    private String location;

    @TableField("reminder")
    private Integer reminder; // 0-否，1-是

    /**
     * 关联的待办ID（可选）
     * 当日程是为待办安排的执行时间时，记录关联
     */
    @TableField("task_id")
    private Long taskId;

    /**
     * 事件类型：1-独立事件，2-待办执行
     * 1-独立事件（会议、约会等）
     * 2-待办执行（关联待办的时间安排）
     */
    @TableField("event_type")
    private Integer eventType;

    @TableField("user_id")
    private Long userId; // 用户ID

}
