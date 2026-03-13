package com.yct.livm.common.model.vo;

import lombok.Data;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/3/13
 * @Description: 习惯打卡统计VO
 */
@Data
public class HabitStatsVO {

    private List<String> labels;

    private List<String> dates;

    private List<Integer> focusMinutes;

    private List<Integer> checkinCounts;
}
