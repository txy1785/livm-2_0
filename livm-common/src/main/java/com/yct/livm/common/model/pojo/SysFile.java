package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/2/2 - 02 - 02 - 17:52
 * @Description: 文件实体类
 */
@Data
@TableName("sys_file")
public class SysFile extends BaseEntity {

    @TableField("user_id")
    private Long userId;

    @TableField("original_filename")
    private String originalFilename;

    @TableField("storage_path")
    private String storagePath;

    @TableField("file_size")
    private Long fileSize;

    @TableField("mime_type")
    private String mimeType;

    @TableField("file_type")
    private String fileType;

    /**
     * 业务模块标识
     */
    @TableField("biz_module")
    private String bizModule;

    /**
     * 关联业务ID（如任务ID、笔记ID等）
     * 知识库文件ID通常为 null
     */
    @TableField("biz_id")
    private Long bizId;

    @TableField("thumbnail_path")
    private String thumbnailPath;

    @TableField("url")
    private String url;

    @TableField("thumbnail_url")
    private String thumbnailUrl;
}
