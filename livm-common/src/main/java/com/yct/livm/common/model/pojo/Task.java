package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:56
 * @Description: 任务实体类
 */
@Data
@TableName("task")
public class Task extends BaseEntity{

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
     * 重复类型：1-每日，2-每周，3-每月，null或0-不重复
     * 注意：如果数据库表中还没有此字段，请先执行数据库迁移脚本
     * 临时使用 exist = false 避免查询错误，执行迁移脚本后改为 exist = true
     */
    @TableField(value = "repeat_type", exist = false)
    private Integer repeatType;

    /**
     * 重复结束类型：1-永不结束，2-指定日期，3-重复次数
     * 注意：如果数据库表中还没有此字段，请先执行数据库迁移脚本
     */
    @TableField(value = "repeat_end_type", exist = false)
    private Integer repeatEndType;

    /**
     * 重复结束日期
     * 注意：如果数据库表中还没有此字段，请先执行数据库迁移脚本
     */
    @TableField(value = "repeat_end_date", exist = false)
    private LocalDateTime repeatEndDate;

    /**
     * 重复次数
     * 注意：如果数据库表中还没有此字段，请先执行数据库迁移脚本
     */
    @TableField(value = "repeat_count", exist = false)
    private Integer repeatCount;

    /**
     * 父任务ID（如果是周期性任务生成的实例，指向父任务）
     * 注意：如果数据库表中还没有此字段，请先执行数据库迁移脚本
     */
    @TableField(value = "parent_task_id", exist = false)
    private Long parentTaskId;

}
