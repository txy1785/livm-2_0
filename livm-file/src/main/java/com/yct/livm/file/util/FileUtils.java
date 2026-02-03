package com.yct.livm.file.util;

import org.apache.commons.io.FilenameUtils;
import org.apache.tika.Tika;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.UUID;

/**
 * @Author: Gx
 * @Date: 2026/2/2 - 02 - 02 - 16:37
 * @Description: 文件工具类
 */
public class FileUtils {

    private static final Tika tika = new Tika();

    /**
     * 生成文件存储路径（按日期分目录）
     * 推荐格式：yyyy/MM/dd/uuid.扩展名
     *
     * 注意：之前这里返回的是 yyyy/MM/dd/uuid/.扩展名，
     *      导致实际文件名形如 ".jpg"（只有后缀，没有前面的名字）。
     *      这里修正为把 uuid 放在文件名部分，避免出现 ".+后缀名" 的情况。
     *
     * @param originalFilename 原始文件名
     * @return 相对路径（相对于存储根目录）
     */
    public static String generateStoragePath(String originalFilename) {
        String datePath = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy/MM/dd"));
        // 2. 安全获取文件的后缀名（如jpg、png、pdf，不含点.）
        String extension = FilenameUtils.getExtension(originalFilename);
        String uuid = UUID.randomUUID().toString().replace("-", "");
        // yyyy/MM/dd/uuid[.ext]
        return datePath + "/" + uuid + (extension.isEmpty() ? "" : "." + extension);
    }

    /**
     * 生成缩略图路径
     * @param originalPath 原图路径
     * @return 缩略图路径
     */
    public static String generateThumbnailPath(String originalPath, String thumbnailPath ) {

        // 1. 移除文件后缀，包括 .
        String pathWithoutExt = FilenameUtils.removeExtension(originalPath);
        // if (thumbnailPath != null && !thumbnailPath.isEmpty()) {
        //     // TODO 是否需要将缩略图放到缩略图目录下，有待考究
        //     pathWithoutExt = pathWithoutExt + thumbnailPath;
        // }
        // 2. 取出后缀，不包括 .
        String extension = FilenameUtils.getExtension(originalPath);
        return pathWithoutExt + "_thumb." + extension;
    }

    /**
     * 检测文件MIME类型
     *
     * @param file 文件
     * @return MIME类型
     */
    public static String detectMimeType(File file) {
        try {
            return tika.detect(file);
        } catch (IOException e) {
            return "application/octet-stream";
        }
    }

    /**
     * 检测为你教案MIME类型（通过字节数组）
     * @param bytes 文件字节数组
     * @param filename 文件名
     * @return MINE类型
     */
    public static String detectMimeType(byte[] bytes, String filename) {
        try {
            return tika.detect(bytes, filename);
        } catch (Exception e) {
            return "application/octet-stream";
        }
    }

    /**
     * 判断是否为图片
     *
     * @param mimeType MIME类型
     * @return 是否位图片
     */
    public static boolean isImage(String mimeType) {
        return mimeType != null && mimeType.startsWith("image/");
    }

    /**
     * 确保目录存在
     *
     * @param path 目录路径
     * @throws IOException IO异常
     */
    public static void ensureDirectoryExists(Path path) throws IOException {
        if (!Files.exists(path)) {
            Files.createDirectories(path);
        }
    }


    /**
     * 获取文件扩展名（小写）
     *
     * @param filename 文件名
     * @return 扩展名（不含点）
     */
    public static String getExtension(String filename) {
        return FilenameUtils.getExtension(filename).toLowerCase();
    }
}
