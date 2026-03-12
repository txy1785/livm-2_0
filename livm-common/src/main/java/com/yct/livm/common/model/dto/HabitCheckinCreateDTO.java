package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDate;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯打卡DTO
 */
@Data
public class HabitCheckinCreateDTO {

    @NotNull(message = "习惯ID不能为空")
    private Long habitId;

    @NotNull(message = "打卡日期不能为空")
    private LocalDate checkinDate;

    /**
     * 时长（分钟）可选
     */
    @PositiveOrZero(message = "时长不能为负数")
    private Integer duration;

    /**
     * 备注（最多1条，文字或图片）
     */
    @Size(max = 1, message = "备注数量不能超过1条")
    private List<HabitCheckinNoteDTO> notes;
}
