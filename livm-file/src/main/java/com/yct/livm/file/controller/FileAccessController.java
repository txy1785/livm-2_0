package com.yct.livm.file.controller;

import com.yct.livm.file.config.FileStorageConfig;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 11:30
 * @Description: 文件访问控制器 - 处理 /api/files/** 路径的静态文件访问
 */
@Slf4j
@RestController
@RequestMapping("/files")
public class FileAccessController {

    @Autowired
    private FileStorageConfig storageConfig;

    /**
     * 访问文件（通过路径访问）
     * 路径格式：/api/files/2026/02/04/uuid.png
     * 使用通配符匹配所有子路径
     *
     * @return 文件资源
     */
    @GetMapping("/**")
    public ResponseEntity<Resource> accessFile() {
        try {
            // 1. 获取请求路径（去掉 /api/files 前缀）
            // Spring会将路径参数自动解析，但我们需要从请求中获取完整路径
            String requestPath = getRequestPath();
            
            // 2. 构建文件系统路径
            Path filePath = Paths.get(storageConfig.getBasePath(), requestPath);
            File file = filePath.toFile();

            // 3. 安全检查：确保文件在存储根目录下（防止路径遍历攻击）
            Path basePath = Paths.get(storageConfig.getBasePath()).normalize();
            Path normalizedFilePath = filePath.normalize();
            if (!normalizedFilePath.startsWith(basePath)) {
                log.warn("非法文件访问尝试：{}", requestPath);
                return ResponseEntity.status(403).build();
            }

            // 4. 检查文件是否存在
            if (!file.exists() || !file.isFile()) {
                // 个人资产库等场景下，历史数据中可能存在已删除的文件路径
                // 这种情况属于「预期内的缺失」，不需要在日志中持续以 WARN 级别刷屏
                log.info("文件不存在：{}", requestPath);
                return ResponseEntity.notFound().build();
            }

            // 5. 封装为Spring资源
            FileSystemResource resource = new FileSystemResource(file);
            if (!resource.isReadable()) {
                log.error("文件不可读：{}", requestPath);
                return ResponseEntity.status(500).build();
            }

            // 6. 探测MIME类型
            String contentType;
            try {
                contentType = Files.probeContentType(file.toPath());
                if (contentType == null) {
                    contentType = MediaType.APPLICATION_OCTET_STREAM_VALUE;
                }
            } catch (IOException e) {
                log.warn("MIME类型探测失败：{}", requestPath, e);
                contentType = MediaType.APPLICATION_OCTET_STREAM_VALUE;
            }

            // 7. 构建响应头
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.parseMediaType(contentType));
            headers.setContentLength(file.length());
            // 设置缓存控制（可选）
            headers.setCacheControl("public, max-age=3600");

            // 8. 返回文件资源
            return ResponseEntity.ok()
                    .headers(headers)
                    .body(resource);

        } catch (Exception e) {
            log.error("文件访问失败", e);
            return ResponseEntity.status(500).build();
        }
    }

    /**
     * 获取请求路径（去掉 /api/files 前缀）
     * 由于Spring的路径匹配问题，我们需要从HttpServletRequest中获取完整路径
     */
    private String getRequestPath() {
        ServletRequestAttributes attributes = (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();
        if (attributes == null) {
            throw new IllegalStateException("无法获取当前请求");
        }
        
        HttpServletRequest request = attributes.getRequest();
        String requestURI = request.getRequestURI();
        
        // 去掉 /api/files 前缀
        String path = requestURI;
        if (path.startsWith("/api/files/")) {
            path = path.substring("/api/files/".length());
        } else if (path.startsWith("/files/")) {
            path = path.substring("/files/".length());
        }
        
        return path;
    }
}
