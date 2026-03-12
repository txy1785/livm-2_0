package com.yct.livm.common.model.vo;

import lombok.Data;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯卡片展示VO
 */
@Data
public class HabitCheckinCardVO {

    private Long id;
    private String title;
    private String description;
    private Integer habitType;
    private Integer targetValue;
    private String unit;
    private Integer totalCount;
    private Integer totalMinutes;
    private List<String> checkedDates;
}
