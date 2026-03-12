package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDate;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯打卡记录
 */
@Data
@TableName("habit_checkin")
public class HabitCheckin extends BaseEntity {

    @TableField("habit_id")
    private Long habitId;

    @TableField("user_id")
    private Long userId;

    @TableField("checkin_date")
    private LocalDate checkinDate;

    /**
     * 仅时长打卡使用（分钟）
     */
    @TableField("duration")
    private Integer duration;
}
