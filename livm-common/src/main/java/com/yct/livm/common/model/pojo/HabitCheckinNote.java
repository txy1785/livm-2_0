package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 打卡备注（文字/图片）
 */
@Data
@TableName("habit_checkin_note")
public class HabitCheckinNote extends BaseEntity {

    @TableField("checkin_id")
    private Long checkinId;

    /**
     * 1=文字 2=图片
     */
    @TableField("note_type")
    private Integer noteType;

    @TableField("content")
    private String content;

    @TableField("image_url")
    private String imageUrl;
}
