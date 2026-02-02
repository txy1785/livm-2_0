# 文件上传模块开发指南 - 03 Mapper与Service层开发

## 一、Mapper层开发

### 1.1 FileMapper接口

创建 `livm-file/src/main/java/com/yct/livm/file/mapper/FileMapper.java`：

```java
package com.yct.livm.file.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.SysFile;
import org.apache.ibatis.annotations.Mapper;

/**
 * 文件Mapper接口
 */
@Mapper
public interface FileMapper extends BaseMapper<SysFile> {
    // MyBatis Plus提供了基础的CRUD方法，无需额外定义
}
```

### 1.2 Mapper XML（可选）

如果需要自定义SQL，创建 `livm-file/src/main/resources/mapper/FileMapper.xml`：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE mapper PUBLIC "-//mybatis.org//DTD Mapper 3.0//EN" 
    "http://mybatis.org/dtd/mybatis-3-mapper.dtd">
<mapper namespace="com.yct.livm.file.mapper.FileMapper">
    <!-- MyBatis Plus已提供基础方法，这里可以添加自定义查询 -->
</mapper>
```

## 二、Service层开发

### 2.1 IFileService接口

创建 `livm-file/src/main/java/com/yct/livm/file/service/IFileService.java`：

```java
package com.yct.livm.file.service;

import com.yct.livm.common.model.dto.FileQueryDTO;
import com.yct.livm.common.model.dto.FileUploadDTO;
import com.yct.livm.common.model.vo.FileVO;
import com.baomidou.mybatisplus.core.metadata.IPage;
import org.springframework.web.multipart.MultipartFile;

/**
 * 文件服务接口
 */
public interface IFileService {
    
    /**
     * 上传文件
     * 
     * @param file 文件
     * @param userId 用户ID
     * @return 文件上传信息
     */
    FileUploadDTO uploadFile(MultipartFile file, Long userId);
    
    /**
     * 删除文件（逻辑删除）
     * 
     * @param fileId 文件ID
     * @param userId 用户ID（用于权限验证）
     */
    void deleteFile(Long fileId, Long userId);
    
    /**
     * 获取文件信息
     * 
     * @param fileId 文件ID
     * @return 文件信息
     */
    FileVO getFileInfo(Long fileId);
    
    /**
     * 分页查询用户文件
     * 
     * @param userId 用户ID
     * @param queryDTO 查询条件
     * @return 分页结果
     */
    IPage<FileVO> listUserFiles(Long userId, FileQueryDTO queryDTO);
    
    /**
     * 获取文件存储路径（用于下载）
     * 
     * @param fileId 文件ID
     * @return 文件绝对路径
     */
    java.io.File getFile(Long fileId);
}
```

### 2.2 FileServiceImpl实现类

创建 `livm-file/src/main/java/com/yct/livm/file/service/impl/FileServiceImpl.java`：

```java
package com.yct.livm.file.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.enums.FileType;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.FileQueryDTO;
import com.yct.livm.common.model.dto.FileUploadDTO;
import com.yct.livm.common.model.pojo.SysFile;
import com.yct.livm.common.model.vo.FileVO;
import com.yct.livm.file.config.FileStorageConfig;
import com.yct.livm.file.mapper.FileMapper;
import com.yct.livm.file.service.IFileService;
import com.yct.livm.file.util.FileUtils;
import com.yct.livm.file.util.ImageProcessor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Arrays;

/**
 * 文件服务实现类
 */
@Slf4j
@Service
public class FileServiceImpl implements IFileService {
    
    @Autowired
    private FileMapper fileMapper;
    
    @Autowired
    private FileStorageConfig storageConfig;
    
    @Autowired
    private ImageProcessor imageProcessor;
    
    @Override
    @Transactional(rollbackFor = Exception.class)
    public FileUploadDTO uploadFile(MultipartFile file, Long userId) {
        // 1. 参数验证
        if (file == null || file.isEmpty()) {
            throw new BusinessException("文件不能为空");
        }
        
        // 2. 文件大小验证
        long fileSize = file.getSize();
        if (fileSize > storageConfig.getUpload().getMaxFileSize()) {
            throw new BusinessException("文件大小超过限制：" + 
                (storageConfig.getUpload().getMaxFileSize() / 1024 / 1024) + "MB");
        }
        
        // 3. 检测MIME类型
        String mimeType;
        try {
            mimeType = FileUtils.detectMimeType(file.getBytes(), file.getOriginalFilename());
        } catch (IOException e) {
            throw new BusinessException("文件读取失败");
        }
        
        // 4. 判断文件类型
        FileType fileType = FileType.fromMimeType(mimeType);
        
        // 5. 图片文件特殊处理
        if (fileType == FileType.IMAGE) {
            // 图片大小验证
            if (fileSize > storageConfig.getUpload().getMaxImageSize()) {
                throw new BusinessException("图片大小超过限制：" + 
                    (storageConfig.getUpload().getMaxImageSize() / 1024 / 1024) + "MB");
            }
            
            // 验证图片格式
            if (!Arrays.asList(storageConfig.getImage().getSupportedFormats()).contains(mimeType)) {
                throw new BusinessException("不支持的图片格式：" + mimeType);
            }
        }
        
        // 6. 生成存储路径
        String originalFilename = file.getOriginalFilename();
        String storagePath = FileUtils.generateStoragePath(originalFilename);
        Path fullPath = Paths.get(storageConfig.getBasePath(), storagePath);
        
        // 7. 确保目录存在
        try {
            FileUtils.ensureDirectoryExists(fullPath.getParent());
        } catch (IOException e) {
            log.error("创建目录失败：{}", fullPath.getParent(), e);
            throw new BusinessException("文件存储失败");
        }
        
        // 8. 保存文件
        try {
            file.transferTo(fullPath.toFile());
        } catch (IOException e) {
            log.error("文件保存失败：{}", fullPath, e);
            throw new BusinessException("文件保存失败");
        }
        
        // 9. 图片处理：生成缩略图
        String thumbnailPath = null;
        String thumbnailUrl = null;
        if (fileType == FileType.IMAGE) {
            try {
                thumbnailPath = imageProcessor.generateThumbnail(
                    fullPath.toFile(),
                    storagePath,
                    storageConfig
                );
                thumbnailUrl = storageConfig.getUrlPrefix() + "/thumbnails/" + thumbnailPath;
            } catch (Exception e) {
                log.error("生成缩略图失败：{}", storagePath, e);
                // 缩略图生成失败不影响主流程，记录日志即可
            }
        }
        
        // 10. 构建访问URL
        String url = storageConfig.getUrlPrefix() + "/" + storagePath;
        
        // 11. 保存文件记录到数据库
        SysFile sysFile = new SysFile();
        sysFile.setUserId(userId);
        sysFile.setOriginalFilename(originalFilename);
        sysFile.setStoragePath(storagePath);
        sysFile.setFileSize(fileSize);
        sysFile.setMimeType(mimeType);
        sysFile.setFileType(fileType.getCode());
        sysFile.setThumbnailPath(thumbnailPath);
        sysFile.setUrl(url);
        sysFile.setThumbnailUrl(thumbnailUrl);
        
        fileMapper.insert(sysFile);
        
        // 12. 构建返回DTO
        FileUploadDTO dto = new FileUploadDTO();
        dto.setId(sysFile.getId());
        dto.setOriginalFilename(originalFilename);
        dto.setUrl(url);
        dto.setThumbnailUrl(thumbnailUrl);
        dto.setFileSize(fileSize);
        dto.setMimeType(mimeType);
        dto.setFileType(fileType.getCode());
        
        log.info("文件上传成功：userId={}, fileId={}, path={}", userId, sysFile.getId(), storagePath);
        return dto;
    }
    
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteFile(Long fileId, Long userId) {
        SysFile sysFile = fileMapper.selectById(fileId);
        if (sysFile == null) {
            throw new BusinessException("文件不存在");
        }
        
        // 权限验证：只能删除自己的文件
        if (!sysFile.getUserId().equals(userId)) {
            throw new BusinessException("无权删除此文件");
        }
        
        // 逻辑删除
        fileMapper.deleteById(fileId);
        
        log.info("文件删除成功：fileId={}, userId={}", fileId, userId);
    }
    
    @Override
    public FileVO getFileInfo(Long fileId) {
        SysFile sysFile = fileMapper.selectById(fileId);
        if (sysFile == null) {
            throw new BusinessException("文件不存在");
        }
        
        FileVO vo = new FileVO();
        BeanUtils.copyProperties(sysFile, vo);
        return vo;
    }
    
    @Override
    public IPage<FileVO> listUserFiles(Long userId, FileQueryDTO queryDTO) {
        Page<SysFile> page = new Page<>(queryDTO.getPageNum(), queryDTO.getPageSize());
        
        LambdaQueryWrapper<SysFile> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(SysFile::getUserId, userId);
        if (queryDTO.getFileType() != null && !queryDTO.getFileType().isEmpty()) {
            wrapper.eq(SysFile::getFileType, queryDTO.getFileType());
        }
        wrapper.orderByDesc(SysFile::getCreateTime);
        
        IPage<SysFile> filePage = fileMapper.selectPage(page, wrapper);
        
        // 转换为VO
        IPage<FileVO> voPage = new Page<>(filePage.getCurrent(), filePage.getSize(), filePage.getTotal());
        voPage.setRecords(filePage.getRecords().stream().map(file -> {
            FileVO vo = new FileVO();
            BeanUtils.copyProperties(file, vo);
            return vo;
        }).toList());
        
        return voPage;
    }
    
    @Override
    public File getFile(Long fileId) {
        SysFile sysFile = fileMapper.selectById(fileId);
        if (sysFile == null) {
            throw new BusinessException("文件不存在");
        }
        
        Path filePath = Paths.get(storageConfig.getBasePath(), sysFile.getStoragePath());
        File file = filePath.toFile();
        
        if (!file.exists()) {
            throw new BusinessException("文件不存在");
        }
        
        return file;
    }
}
```

## 三、图片处理工具类（核心）

### 3.1 ImageProcessor类

创建 `livm-file/src/main/java/com/yct/livm/file/util/ImageProcessor.java`：

```java
package com.yct.livm.file.util;

import com.yct.livm.file.config.FileStorageConfig;
import lombok.extern.slf4j.Slf4j;
import net.coobird.thumbnailator.Thumbnails;
import net.coobird.thumbnailator.geometry.Positions;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * 图片处理工具类
 * 
 * 核心功能：
 * 1. 生成缩略图
 * 2. 控制图片质量
 * 3. 保持图片比例
 */
@Slf4j
public class ImageProcessor {
    
    /**
     * 生成缩略图
     * 
     * @param originalFile 原图文件
     * @param originalPath 原图相对路径（用于生成缩略图路径）
     * @param config 配置
     * @return 缩略图相对路径
     * @throws IOException IO异常
     */
    public String generateThumbnail(File originalFile, String originalPath, FileStorageConfig config) 
            throws IOException {
        
        FileStorageConfig.ImageConfig imageConfig = config.getImage();
        
        // 1. 生成缩略图路径
        String thumbnailRelativePath = FileUtils.generateThumbnailPath(originalPath);
        Path thumbnailFullPath = Paths.get(config.getBasePath(), thumbnailRelativePath);
        
        // 2. 确保缩略图目录存在
        FileUtils.ensureDirectoryExists(thumbnailFullPath.getParent());
        
        // 3. 获取原图尺寸
        int originalWidth = Thumbnails.of(originalFile).size(1, 1).asBufferedImage().getWidth();
        int originalHeight = Thumbnails.of(originalFile).size(1, 1).asBufferedImage().getHeight();
        
        // 4. 计算缩略图尺寸（保持宽高比）
        int maxWidth = imageConfig.getThumbnailMaxWidth();
        int maxHeight = imageConfig.getThumbnailMaxHeight();
        
        int thumbnailWidth = originalWidth;
        int thumbnailHeight = originalHeight;
        
        // 如果原图尺寸小于等于最大尺寸，不进行缩放（但可能仍需要压缩质量）
        if (originalWidth > maxWidth || originalHeight > maxHeight) {
            // 计算缩放比例
            double widthRatio = (double) maxWidth / originalWidth;
            double heightRatio = (double) maxHeight / originalHeight;
            double ratio = Math.min(widthRatio, heightRatio);
            
            thumbnailWidth = (int) (originalWidth * ratio);
            thumbnailHeight = (int) (originalHeight * ratio);
        }
        
        // 5. 生成缩略图
        // 关键点：使用outputQuality控制JPEG质量，outputFormat指定输出格式
        Thumbnails.of(originalFile)
            .size(thumbnailWidth, thumbnailHeight)  // 设置目标尺寸
            .outputQuality(imageConfig.getThumbnailQuality())  // 设置质量（0-1，0.8表示80%）
            .outputFormat(getOutputFormat(originalFile))  // 保持原格式
            .toFile(thumbnailFullPath.toFile());
        
        log.info("缩略图生成成功：{} -> {}, 尺寸：{}x{}, 质量：{}", 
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
     * 
     * @param originalFile 原图文件
     * @param outputPath 输出路径
     * @param quality 质量（0-1）
     * @throws IOException IO异常
     */
    public void compressImage(File originalFile, Path outputPath, float quality) throws IOException {
        Thumbnails.of(originalFile)
            .scale(1.0)  // 保持原始尺寸
            .outputQuality(quality)  // 设置质量
            .outputFormat(getOutputFormat(originalFile))
            .toFile(outputPath.toFile());
    }
}
```

## 四、图片质量控制详解

### 4.1 质量参数说明

**outputQuality参数（0.0 - 1.0）**：
- `1.0`：100%质量，无损（仅对JPEG有效）
- `0.9`：90%质量，几乎看不出差异，文件稍大
- `0.8`：80%质量，**推荐值**，平衡质量和文件大小
- `0.7`：70%质量，轻微质量损失，文件明显减小
- `0.6`：60%质量，开始有明显质量损失
- `0.5`以下：质量损失明显，不推荐

### 4.2 格式选择

1. **JPEG（.jpg）**：
   - 有损压缩，适合照片、复杂图像
   - `outputQuality` 参数有效
   - 文件小，加载快

2. **PNG（.png）**：
   - 无损压缩，适合图标、简单图形
   - `outputQuality` 参数**无效**（PNG本身就是无损的）
   - 文件较大，但质量完美

3. **WebP（.webp）**：
   - 现代格式，压缩率更高
   - 需要浏览器支持

### 4.3 尺寸控制

**缩略图尺寸策略**：
- 如果原图 `800x600`，最大尺寸 `800x800`，则缩略图为 `800x600`（不缩放）
- 如果原图 `2000x1500`，最大尺寸 `800x800`，则缩略图为 `800x600`（按比例缩放）
- 如果原图 `500x800`，最大尺寸 `800x800`，则缩略图为 `500x800`（不缩放）

### 4.4 最佳实践

1. **原图保存**：
   - JPEG：`quality = 1.0`（100%质量）
   - PNG：保持原格式（无损）

2. **缩略图生成**：
   - JPEG：`quality = 0.75-0.85`（推荐0.8）
   - PNG：保持PNG格式，但可以缩小尺寸

3. **测试建议**：
   - 上传不同尺寸的图片（小、中、大）
   - 对比不同quality值的效果
   - 找到质量和文件大小的平衡点

## 五、配置MyBatis扫描

在 `livm-starter` 的启动类或配置类中，确保扫描 `livm-file` 模块的Mapper：

```java
@SpringBootApplication
@MapperScan(basePackages = {
    "com.yct.livm.web.front.mapper",
    "com.yct.livm.web.admin.mapper",
    "com.yct.livm.file.mapper"  // 新增
})
public class LifeManagerApplication {
    // ...
}
```

## 下一步

Service层开发完成后，继续阅读：
- **[04-Controller层开发](./文件上传模块开发指南-04-Controller层开发.md)**
