package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalTime;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:56
 * @Description:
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

    @TableField("schedule_date")
    private LocalDate scheduleDate; // 日程日期

    @TableField("start_time")
    private LocalTime startTime; // 开始时间

    @TableField("end_time")
    private LocalTime endTime; // 结束时间

    /**
     * 日程地点
     */
    @TableField("location")
    private String location;

    @TableField("reminder")
    private Integer reminder; // 0-否，1-是

    @TableField("user_id")
    private Long userId; // 用户ID

}
