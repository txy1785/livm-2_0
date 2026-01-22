package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 10:10
 * @Description:
 */
@Data
public class FolderCreateDTO {

    @NotNull(message = "父文件夹Id不能为空")
    private Long parentId;

    @NotBlank(message = "文件夹名称不能为空")
    private String name;

    private Integer sort = 0;
}
