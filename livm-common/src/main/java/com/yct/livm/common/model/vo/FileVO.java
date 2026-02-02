package com.yct.livm.common.model.vo;

import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/2/2 - 02 - 02 - 17:54
 * @Description: 文件视图对象
 */
@Data
public class FileVO {
    private Long id;
    private String originalFilename;
    private String url;
    private String thumbnailUrl;
    private Long fileSize;
    private String mimeType;
    private String fileType;
    private String createTime;
}
