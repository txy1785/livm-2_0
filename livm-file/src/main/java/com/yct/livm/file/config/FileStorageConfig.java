package com.yct.livm.file.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

/**
 * @Author: Gx
 * @Date: 2026/2/2 - 02 - 02 - 15:56
 * @Description: 文件存储配置
 * 通过 application.yml 配置
 */
@Data
@Configuration
@ConfigurationProperties(prefix = "file.storage")
public class FileStorageConfig {

    /**
     * 文件存储根目录（绝对路径）
     * 例如：E:/A_TXY/life-manager/uploads
     */
    private String basePath = "uploads";

    /**
     * 文件访问URL前缀
     * 例如：/api/files
     */
    private String urlPrefix = "/api/files";

    /**
     * 图片相关配置
     */
    private ImageConfig image = new ImageConfig();

    @Data
    public static class ImageConfig {
        /**
         * 缩略图保存目录（相对于basePath）
         */
        private String thumbnailPath = "thumbnails";

        /**
         * 缩略图最大宽度（像素）
         */
        private Integer thumbnailMaxWidth = 800;

        /**
         * 缩略图最大高度（像素）
         */
        private Integer thumbnailMaxHeight = 800;

        /**
         * 缩略图质量（0-100，值越高质量越好）
         * 建议值：75-85，平衡质量和文件大小
         */
        private Float thumbnailQuality = 0.80f;

        /**
         * 原图质量（0-100）
         * 100表示无损保存（仅对JPEG有效）
         * PNG格式不受此参数影响（PNG是无损格式）
         */
        private Float originalQuality = 1.0f;

        /**
         * 支持的图片格式（MIME类型）
         */
        private String[] supportedFormats = {
                "image/jpeg",
                "image/png",
                "image/gif",
                "image/webp"
        };
    }

    /**
     * 文件上传相关配置
     */
    private UploadConfig upload = new UploadConfig();

    @Data
    public static class UploadConfig {
        /**
         * 单个文件最大大小（字节）
         * 默认10MB
         */
        private Long maxFileSize = 10 * 1024 * 1024L;

        /**
         * 图片文件最大大小（字节）
         * 默认5MB
         */
        private Long maxImageSize = 5 * 1024 * 1024L;
    }
}
