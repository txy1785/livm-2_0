# 文件上传模块开发指南 - 04 Controller层开发

## 一、FileController开发

### 1.1 FileController类

创建 `livm-file/src/main/java/com/yct/livm/file/controller/FileController.java`：

```java
package com.yct.livm.file.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.yct.livm.common.model.dto.FileQueryDTO;
import com.yct.livm.common.model.dto.FileUploadDTO;
import com.yct.livm.common.model.vo.FileVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.file.service.IFileService;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;

/**
 * 文件管理控制器
 */
@Slf4j
@RestController
@RequestMapping("/front/files")
@Validated
public class FileController {
    
    @Autowired
    private IFileService fileService;
    
    /**
     * 上传文件
     * 
     * @param file 文件
     * @return 文件信息
     */
    @PostMapping("/upload")
    public Result<FileUploadDTO> upload(@RequestParam("file") MultipartFile file) {
        Long userId = SecurityUtils.getCurrentUserId();
        FileUploadDTO dto = fileService.uploadFile(file, userId);
        return Result.success(dto);
    }
    
    /**
     * 删除文件
     * 
     * @param fileId 文件ID
     * @return 操作结果
     */
    @DeleteMapping("/{fileId}")
    public Result<Boolean> delete(@PathVariable Long fileId) {
        Long userId = SecurityUtils.getCurrentUserId();
        fileService.deleteFile(fileId, userId);
        return Result.success(true);
    }
    
    /**
     * 获取文件信息
     * 
     * @param fileId 文件ID
     * @return 文件信息
     */
    @GetMapping("/{fileId}")
    public Result<FileVO> getFileInfo(@PathVariable Long fileId) {
        FileVO vo = fileService.getFileInfo(fileId);
        return Result.success(vo);
    }
    
    /**
     * 分页查询用户文件
     * 
     * @param queryDTO 查询条件
     * @return 分页结果
     */
    @GetMapping("/list")
    public Result<IPage<FileVO>> listFiles(FileQueryDTO queryDTO) {
        Long userId = SecurityUtils.getCurrentUserId();
        IPage<FileVO> page = fileService.listUserFiles(userId, queryDTO);
        return Result.success(page);
    }
    
    /**
     * 下载/访问文件
     * 
     * @param fileId 文件ID
     * @param response HTTP响应
     * @return 文件资源
     */
    @GetMapping("/download/{fileId}")
    public ResponseEntity<Resource> download(@PathVariable Long fileId, HttpServletResponse response) {
        File file = fileService.getFile(fileId);
        
        Resource resource = new FileSystemResource(file);
        
        if (!resource.exists()) {
            return ResponseEntity.notFound().build();
        }
        
        // 设置响应头
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
        headers.setContentDispositionFormData("attachment", file.getName());
        headers.setContentLength(file.length());
        
        return ResponseEntity.ok()
            .headers(headers)
            .body(resource);
    }
    
    /**
     * 访问文件（直接显示，不下载）
     * 用于图片预览等场景
     * 
     * @param fileId 文件ID
     * @return 文件资源
     */
    @GetMapping("/access/{fileId}")
    public ResponseEntity<Resource> access(@PathVariable Long fileId) {
        File file = fileService.getFile(fileId);
        Resource resource = new FileSystemResource(file);
        
        if (!resource.exists()) {
            return ResponseEntity.notFound().build();
        }
        
        // 检测MIME类型
        String contentType;
        try {
            contentType = Files.probeContentType(file.toPath());
            if (contentType == null) {
                contentType = "application/octet-stream";
            }
        } catch (IOException e) {
            contentType = "application/octet-stream";
        }
        
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.parseMediaType(contentType));
        headers.setContentLength(file.length());
        
        return ResponseEntity.ok()
            .headers(headers)
            .body(resource);
    }
    
    /**
     * 访问缩略图
     * 
     * @param fileId 文件ID
     * @return 缩略图资源
     */
    @GetMapping("/thumbnails/{fileId}")
    public ResponseEntity<Resource> getThumbnail(@PathVariable Long fileId) {
        FileVO fileVO = fileService.getFileInfo(fileId);
        
        // 检查是否有缩略图
        if (fileVO.getThumbnailUrl() == null || fileVO.getThumbnailUrl().isEmpty()) {
            // 如果没有缩略图，返回原图
            return access(fileId);
        }
        
        // 从thumbnailUrl中提取路径
        // URL格式：/api/files/thumbnails/2026/01/26/uuid_thumb.jpg
        String thumbnailUrl = fileVO.getThumbnailUrl();
        String path = thumbnailUrl.replace("/api/files/thumbnails/", "");
        
        // 构建文件路径（需要根据实际配置调整）
        File thumbnailFile = new File("E:/A_TXY/life-manager/uploads/thumbnails/" + path);
        
        if (!thumbnailFile.exists()) {
            // 缩略图不存在，返回原图
            return access(fileId);
        }
        
        Resource resource = new FileSystemResource(thumbnailFile);
        
        String contentType;
        try {
            contentType = Files.probeContentType(thumbnailFile.toPath());
            if (contentType == null) {
                contentType = "image/jpeg";
            }
        } catch (IOException e) {
            contentType = "image/jpeg";
        }
        
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.parseMediaType(contentType));
        headers.setContentLength(thumbnailFile.length());
        
        return ResponseEntity.ok()
            .headers(headers)
            .body(resource);
    }
}
```

### 1.2 文件访问路径优化（可选）

为了更好的URL管理，可以创建一个文件访问的静态资源处理器。但考虑到项目架构，我们使用Controller方式更灵活。

## 二、文件访问URL设计

### 2.1 URL规则

| 功能 | URL | 说明 |
|------|-----|------|
| 上传文件 | `POST /api/front/files/upload` | 上传文件 |
| 删除文件 | `DELETE /api/front/files/{fileId}` | 删除文件 |
| 获取文件信息 | `GET /api/front/files/{fileId}` | 获取文件元信息 |
| 文件列表 | `GET /api/front/files/list` | 分页查询文件 |
| 下载文件 | `GET /api/front/files/download/{fileId}` | 下载文件（触发浏览器下载） |
| 访问文件 | `GET /api/front/files/access/{fileId}` | 直接访问文件（图片预览） |
| 访问缩略图 | `GET /api/front/files/thumbnails/{fileId}` | 访问缩略图 |

### 2.2 URL生成逻辑

在 `FileServiceImpl.uploadFile()` 中：
- 原图URL：`/api/files/{storagePath}`（如：`/api/files/2026/01/26/uuid.jpg`）
- 缩略图URL：`/api/files/thumbnails/{thumbnailPath}`（如：`/api/files/thumbnails/2026/01/26/uuid_thumb.jpg`）

**注意**：实际项目中，建议使用统一的URL前缀配置，避免硬编码。

## 三、优化缩略图访问

### 3.1 改进缩略图访问方法

上面的 `getThumbnail` 方法中硬编码了路径，可以优化为：

```java
@GetMapping("/thumbnails/{fileId}")
public ResponseEntity<Resource> getThumbnail(@PathVariable Long fileId) {
    FileVO fileVO = fileService.getFileInfo(fileId);
    
    // 检查是否有缩略图
    if (fileVO.getThumbnailUrl() == null || fileVO.getThumbnailUrl().isEmpty()) {
        return access(fileId);
    }
    
    // 从数据库获取缩略图路径
    // 注意：这里需要修改Service，添加获取缩略图文件的方法
    File thumbnailFile = fileService.getThumbnailFile(fileId);
    
    if (thumbnailFile == null || !thumbnailFile.exists()) {
        return access(fileId);
    }
    
    Resource resource = new FileSystemResource(thumbnailFile);
    
    String contentType;
    try {
        contentType = Files.probeContentType(thumbnailFile.toPath());
        if (contentType == null) {
            contentType = "image/jpeg";
        }
    } catch (IOException e) {
        contentType = "image/jpeg";
    }
    
    HttpHeaders headers = new HttpHeaders();
    headers.setContentType(MediaType.parseMediaType(contentType));
    headers.setContentLength(thumbnailFile.length());
    
    return ResponseEntity.ok()
        .headers(headers)
        .body(resource);
}
```

### 3.2 在Service中添加获取缩略图方法

在 `IFileService` 中添加：

```java
/**
 * 获取缩略图文件
 * 
 * @param fileId 文件ID
 * @return 缩略图文件
 */
File getThumbnailFile(Long fileId);
```

在 `FileServiceImpl` 中实现：

```java
@Override
public File getThumbnailFile(Long fileId) {
    SysFile sysFile = fileMapper.selectById(fileId);
    if (sysFile == null || sysFile.getThumbnailPath() == null) {
        return null;
    }
    
    Path thumbnailPath = Paths.get(storageConfig.getBasePath(), sysFile.getThumbnailPath());
    File file = thumbnailPath.toFile();
    
    if (!file.exists()) {
        return null;
    }
    
    return file;
}
```

## 四、跨域配置（如需要）

如果前端和后端不在同一域名，需要在 `livm-starter` 中添加跨域配置。

## 五、文件大小限制配置

在 `application.yml` 中配置Spring Boot的文件上传限制：

```yaml
spring:
  servlet:
    multipart:
      max-file-size: 10MB
      max-request-size: 10MB
```

## 下一步

Controller层开发完成后，继续阅读：
- **[05-前端集成开发](./文件上传模块开发指南-05-前端集成开发.md)**
