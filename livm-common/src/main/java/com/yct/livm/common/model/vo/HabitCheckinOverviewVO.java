package com.yct.livm.common.model.vo;

import lombok.Data;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯打卡页面概览
 */
@Data
public class HabitCheckinOverviewVO {

    private List<HabitWeekDayVO> weekDays;
    private List<HabitCheckinCardVO> habits;
}
