package com.yct.livm.common.model.dto;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/16 - 01 - 16 - 14:26
 * @Description: 任务查询条件DTO
 */
@Data
public class TaskQueryDTO {

    private String taskName; // 任务名称（模糊查询）

    private Integer taskType; // 任务类型

    private Integer priority; // 优先级

    private Integer status; // 状态

    private Long userId; // 用户ID

    private LocalDateTime startTimeBegin; // 开始时间范围-开始

    private LocalDateTime startTimeEnd; // 开始时间范围-结束

    private LocalDateTime endTimeBegin; // 结束时间范围-开始

    private LocalDateTime endTimeEnd; // 结束时间范围-结束
}
