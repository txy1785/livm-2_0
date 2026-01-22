package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 14:55
 * @Description: 笔记更新数据传输对象
 */
@Data
public class NoteUpdateDTO {

    @NotBlank(message = "笔记标题不能为空")
    private String title;

    private String content;

    @NotNull(message = "文件夹ID不能为空")
    private Long folderId;
}
