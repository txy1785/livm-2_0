package com.yct.livm.common.model.dto;

import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/2/2 - 02 - 02 - 17:54
 * @Description: 文件查询DTO
 */
@Data
public class FileQueryDTO {
    /**
     * 文件类型（可选）
     */
    private String fileType;

    /**
     * 页码
     */
    private Integer pageNum = 1;

    /**
     * 每页大小
     */
    private Integer pageSize = 10;
}
