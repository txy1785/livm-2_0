package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalTime;

/**
 * @Author: Gx
 * @Date: 2026/1/19 - 01 - 19 - 16:33
 * @Description:
 */
@Data
public class UpDataScheduleDTO {


    @NotNull(message = "日程ID不能为空")
    private Long id;

    @Size(max = 100, message = "日程标题长度不能超过100个字符")
    private String title;

    @Size(max = 1000, message = "日程内容长度不能超过1000个字符")
    private String content;

    private LocalDate scheduleDate;

    private LocalTime startTime;

    private LocalTime endTime;

    @Size(max = 200, message = "地点长度不能超过200个字符")
    private String location;

    private Integer reminder; // 0-否，1-是
}
