package com.yct.livm.common.model.dto;

import lombok.Data;

import java.time.LocalDate;

/**
 * @Author: Gx
 * @Date: 2026/1/19 - 01 - 19 - 15:22
 * @Description: 日程查询条件DTO
 */
@Data
public class ScheduleQueryDTO {

    private String title; // 标题（模糊查询）

    private Long userId; // 用户ID

    private LocalDate scheduleDateBegin; // 日程日期范围-开始

    private LocalDate scheduleDateEnd; // 日程日期范围-结束

    private Integer reminder; // 是否提醒

}
