package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 通知实体类
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Data
@TableName("notification")
public class Notification extends BaseEntity {

    /**
     * 用户ID
     */
    @TableField("user_id")
    private Long userId;

    /**
     * 通知类型：1-任务提醒，2-日程提醒，3-系统消息
     */
    @TableField("notification_type")
    private Integer notificationType;

    /**
     * 通知标题
     */
    @TableField("title")
    private String title;

    /**
     * 通知内容
     */
    @TableField("content")
    private String content;

    /**
     * 关联业务ID（如任务ID、日程ID等）
     */
    @TableField("biz_id")
    private Long bizId;

    /**
     * 是否已读：0-未读，1-已读
     */
    @TableField("is_read")
    private Integer isRead;

    /**
     * 阅读时间
     */
    @TableField("read_time")
    private LocalDateTime readTime;
}
