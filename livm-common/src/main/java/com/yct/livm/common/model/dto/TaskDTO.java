package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:57
 * @Description: 待办事项数据传输对象（原任务）
 */
@Data
public class TaskDTO {

    private Long id;

    @NotBlank(message = "任务名称不能为空")
    @Size(max = 100, message = "任务名称长度不能超过100个字符")
    private String taskName;

    @Size(max = 1000, message = "任务描述长度不能超过1000个字符")
    private String taskDesc;

    private Integer taskType; // 1-日常，2-工作，3-学习

    private Integer priority; // 1-高，2-中，3-低

    private Integer status; // 0-待办，1-进行中，2-已完成

    /**
     * 截止时间（deadline）
     */
    private LocalDateTime deadline;

    /**
     * 关联的日程ID（创建时可选）
     */
    private Long scheduleId;

    /**
     * 开始时间（已废弃，保留用于兼容）
     * @deprecated 待办事项应使用deadline（截止时间）
     */
    @Deprecated
    private LocalDateTime startTime;

    /**
     * 结束时间（已废弃，保留用于兼容）
     * @deprecated 待办事项应使用deadline（截止时间）
     */
    @Deprecated
    private LocalDateTime endTime;

    /**
     * 重复类型：1-每日，2-每周，3-每月
     */
    private Integer repeatType;

    /**
     * 重复结束类型：1-永不结束，2-指定日期，3-重复次数
     */
    private Integer repeatEndType;

    /**
     * 重复结束日期
     */
    private LocalDateTime repeatEndDate;

    /**
     * 重复次数
     */
    private Integer repeatCount;

    // 注意：userId 通常从当前登录用户获取，不需要前端传递
}
