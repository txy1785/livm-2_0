package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 10:12
 * @Description:
 */
@Data
public class FolderUpdateDTO {

    @NotBlank(message = "文件夹名称不能为空")
    private String name;

    private Long parentId; // 允许移动文件夹

    private Integer sort;
}
