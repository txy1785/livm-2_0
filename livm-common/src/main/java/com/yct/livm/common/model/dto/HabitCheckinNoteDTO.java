package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 打卡备注DTO
 */
@Data
public class HabitCheckinNoteDTO {

    /**
     * 1=文字 2=图片
     */
    @NotNull(message = "备注类型不能为空")
    private Integer noteType;

    @Size(max = 500, message = "备注内容不能超过500字符")
    private String content;

    @Size(max = 512, message = "图片地址不能超过512字符")
    private String imageUrl;
}
