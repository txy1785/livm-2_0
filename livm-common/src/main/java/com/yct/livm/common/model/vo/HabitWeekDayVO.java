package com.yct.livm.common.model.vo;

import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 近7天打卡日期展示
 */
@Data
public class HabitWeekDayVO {

    private String date;   // yyyy-MM-dd
    private String label;  // 日一二三四五六
    private Integer day;   // 日
}
