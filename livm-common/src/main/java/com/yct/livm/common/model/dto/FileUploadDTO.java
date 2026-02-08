package com.yct.livm.common.model.dto;

import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/2/2 - 02 - 02 - 17:53
 * @Description: 文件上传DTO
 */
@Data
public class FileUploadDTO {
    /**
     * 文件ID
     */
    private Long id;

    /**
     * 原始文件名
     */
    private String originalFilename;

    /**
     * 文件URL（用于Markdown中引用）
     */
    private String url;

    /**
     * 缩略图URL（仅图片）
     */
    private String thumbnailUrl;

    /**
     * 文件大小（字节）
     */
    private Long fileSize;

    /**
     * MIME类型
     */
    private String mimeType;

    /**
     * 文件类型
     */
    private String fileType;

    /**
     * 业务模块
     */
    private String bizModule;

    /**
     * 关联业务ID
     */
    private Long bizId;
}
