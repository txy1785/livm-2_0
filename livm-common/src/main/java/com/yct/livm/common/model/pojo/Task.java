package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:56
 * @Description:
 */
@Data
@TableName("task")
public class Task {

    /**
     * 任务ID（主键，自增）
     */
    @TableId(type = IdType.AUTO)
    private Long id;

    /**
     * 任务名称
     */
    @TableField("task_name")
    private String taskName;

    /**
     * 任务描述
     */
    @TableField("task_desc")
    private String taskDesc;

    /**
     * 任务类型：1-日常，2-工作，3-学习
     */
    @TableField("task_type")
    private Integer taskType;

    /**
     * 优先级：1-高，2-中，3-低
     */
    @TableField("priority")
    private Integer priority;

    /**
     * 状态：0-待办，1-进行中，2-已完成
     */
    @TableField("status")
    private Integer status;

    /**
     * 开始时间
     */
    @TableField("start_time")
    private LocalDateTime startTime;

    /**
     * 结束时间
     */
    @TableField("end_time")
    private LocalDateTime endTime;

    /**
     * 创建用户ID
     */
    @TableField("user_id")
    private Long userId;

    /**
     * 创建时间（MyBatis-Plus自动填充）
     */
    @TableField(value = "create_time", fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    /**
     * 更新时间（MyBatis-Plus自动填充）
     */
    @TableField(value = "update_time", fill = FieldFill.UPDATE)
    private LocalDateTime updateTime;

    /**
     * 删除标志：0-未删除，1-已删除
     */
    @TableField("del_flag")
    private Integer delFlag;

    /**
     * 任务表预留字段1：存字符串（如项目名称/任务标签）
     */
    @TableField("reserve1")
    private String reserve1;

    /**
     * 任务表预留字段2：存数字（如父任务ID/预估耗时）
     */
    @TableField("reserve2")
    private Long reserve2;

}
