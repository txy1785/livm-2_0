package com.yct.livm.common.model.dto;

import lombok.Data;

import java.time.LocalDateTime;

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
     * 文件名关键字（可选）
     * 将用于 original_filename 的模糊匹配：LIKE %keyword%
     */
    private String keyword;

    /**
     * 上传开始时间（可选）
     * 用于过滤 create_time >= startTime
     */
    private LocalDateTime startTime;

    /**
     * 上传结束时间（可选）
     * 用于过滤 create_time <= endTime
     */
    private LocalDateTime endTime;

    /**
     * 页码
     */
    private Integer pageNum = 1;

    /**
     * 每页大小
     */
    private Integer pageSize = 10;

    /**
     * 业务模块（可选）
     * 用于过滤特定业务模块的文件
     */
    private String bizModule;

    /**
     * 关联业务ID（可选）
     * 用于查询特定业务实体的文件
     */
    private Long bizId;
}
