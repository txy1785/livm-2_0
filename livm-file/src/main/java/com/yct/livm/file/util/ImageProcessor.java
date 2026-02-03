package com.yct.livm.file.util;

import com.yct.livm.file.config.FileStorageConfig;
import lombok.extern.slf4j.Slf4j;
import net.coobird.thumbnailator.Thumbnails;
import org.springframework.context.annotation.Configuration;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * @Author: Gx
 * @Date: 2026/2/3 - 02 - 03 - 9:38
 * @Description: 图片处理工具类
 *
 * 核心功能：
 * 1. 生成缩略图
 * 2. 控制图片质量
 * 3. 保持图片比例
 */
@Slf4j
@Configuration
public class ImageProcessor {

    /**
     *
     * 生成缩略图
     *
     * @param originalFile 原图文件
     * @param originalPath 原图想对路径（用于生成缩略图路径）
     * @param config 配置
     * @return 缩略图相对路径
     * @throws IOException IO异常
     */
    public String generaThumbnail(File originalFile, String originalPath, FileStorageConfig config)
        throws IOException {

        FileStorageConfig.ImageConfig imageConfig = config.getImage();

        // 1. 生成缩略图路径
        String thumbnailRelativePath = FileUtils.generateThumbnailPath(originalPath, imageConfig.getThumbnailPath());
        Path thumbnailFullPath = Paths.get(config.getBasePath(), thumbnailRelativePath);

        // 2. 确保缩略图目录存在
        FileUtils.ensureDirectoryExists(thumbnailFullPath.getParent());

        // 3. 获取原图尺寸
        // 注意：不能用 Thumbnails.size(1,1) 来“探测尺寸”，那会先生成 1×1 的图，导致宽高永远是 1
        BufferedImage originalImage = ImageIO.read(originalFile);
        if (originalImage == null) {
            throw new IOException("无法读取图片文件：" + originalFile.getName());
        }
        int originalWidth = originalImage.getWidth();
        int originalHeight = originalImage.getHeight();


        // 4. 计算缩略图尺寸（保持宽高比）
        Integer maxWidth = imageConfig.getThumbnailMaxWidth();
        Integer maxHeight = imageConfig.getThumbnailMaxHeight();

        int thumbnailWidth = originalWidth;
        int thumbnailHeight = originalHeight;

        // 4.1 如果原图尺寸小于或等于最大尺寸，不进行缩放（但可能仍需要压缩质量）
        if (originalWidth > maxWidth || originalHeight > maxHeight) {
            // 4.2 计算缩放比例
            double widthRatio = (double) maxWidth / originalWidth;
            double heightRatio = (double) maxHeight / originalHeight;
            double ratio = Math.min(widthRatio, heightRatio);

            thumbnailWidth = (int) (originalWidth * ratio);
            thumbnailHeight = (int) (originalHeight * ratio);
        }

        // 5. 生成缩略图
        // 关键点：使用outputQuality控制JPEG质量，outPutFormat指定输出格式
        Thumbnails.of(originalFile)
                .size(thumbnailWidth, thumbnailHeight) // 设置目标尺寸
                .outputQuality(imageConfig.getThumbnailQuality()) // 设置质量（0-1， 0.8表示80%）
                .outputFormat(getOutputFormat(originalFile)) // 保持原格式
                .toFile(thumbnailFullPath.toFile());

        log.info("缩略图生成成功：{} -> {}，尺寸：{}×{}，质量：{}",
                originalPath, thumbnailRelativePath,
                thumbnailWidth, thumbnailHeight,
                imageConfig.getThumbnailQuality());

        return thumbnailRelativePath;
    }

    /**
     * 获取输出格式（根据原图格式）
     *
     * @param file 原图文件
     * @return 格式字符串（jpg, png等）
     */
    private String getOutputFormat(File file) {
        String extension = FileUtils.getExtension(file.getName()).toLowerCase();
        // PNG保持PNG格式（无损），其他转为JPEG
        if ("png".equals(extension)) {
            return "png";
        }
        return "jpg";
    }

    /**
     * 压缩图片（可选功能：用于进一步压缩原图）
     * 保持原尺寸
     *
     * @param originalFile 原图文件
     * @param outputPath 输出路径
     * @param quality 质量（0-1）
     * @throws IOException IO异常
     */
    public void compressImage(File originalFile, Path outputPath, float quality)
            throws IOException {
        Thumbnails.of(originalFile)
                .scale(1.0) // 保持原尺寸
                .outputQuality(quality) // 设置质量
                .outputFormat(getOutputFormat(originalFile))
                .toFile(outputPath.toFile());
    }

}
