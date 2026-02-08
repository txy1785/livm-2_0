package com.yct.livm.file.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.yct.livm.common.enums.BizModule;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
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
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.IIOException;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/2/3 - 02 - 03 - 15:28
 * @Description:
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
     * 上传文件到知识库（大模型学习用）
     *
     * @param file 文件
     * @return 文件信息
     */
    @PostMapping("/upload/knowledge")
    public Result<FileUploadDTO> uploadKnowledgeFile(@RequestParam("file") MultipartFile file) {
        Long userId = SecurityUtils.getCurrentUserId();
        FileUploadDTO dto = fileService.uploadKnowledgeFile(file, userId);
        return Result.success(dto);
    }

    /**
     * 上传文件（支持指定业务模块）
     *
     * @param file 文件
     * @param bizModule 业务模块（可选，默认为 ASSET_LIB）
     * @param bizId 关联业务ID（可选）
     * @return 文件信息
     */
    @PostMapping("/upload/with-module")
    public Result<FileUploadDTO> uploadWithModule(
            @RequestParam("file") MultipartFile file,
            @RequestParam(required = false, defaultValue = "ASSET_LIB") String bizModule,
            @RequestParam(required = false) Long bizId) {
        Long userId = SecurityUtils.getCurrentUserId();
        FileUploadDTO dto = fileService.uploadFile(file, userId, bizModule, bizId);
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
        return Result.success(fileService.deleteFile(fileId, userId));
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
     * @param pageNum
     * @param pageSize
     * @param fileType 文件类型
     * @return 分页结果
     */
    @GetMapping("/list")
    public Result<IPage<FileVO>> listFiles(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String fileType,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String bizModule,  // 新增：业务模块过滤
            @RequestParam(required = false) Long bizId,         // 新增：关联业务ID过滤
            @RequestParam(required = false)
            @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime startTime,
            @RequestParam(required = false)
            @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime endTime
    ) {
        Long userId = SecurityUtils.getCurrentUserId();

        FileQueryDTO queryDTO = new FileQueryDTO();
        queryDTO.setPageNum(pageNum);
        queryDTO.setPageSize(pageSize);
        if (fileType != null && !fileType.isEmpty()) {
            queryDTO.setFileType(fileType);
        }
        if (keyword != null && !keyword.isEmpty()) {
            queryDTO.setKeyword(keyword.trim());
        }
        if (bizModule != null && !bizModule.isEmpty()) {
            queryDTO.setBizModule(bizModule);
        }
        if (bizId != null) {
            queryDTO.setBizId(bizId);
        }
        queryDTO.setStartTime(startTime);
        queryDTO.setEndTime(endTime);

        IPage<FileVO> page = fileService.listUserFiles(userId, queryDTO);
        return Result.success(page);
    }

    /**
     * 查询知识库文件列表（便捷接口）
     */
    @GetMapping("/knowledge/list")
    public Result<IPage<FileVO>> listKnowledgeFiles(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String keyword
    ) {
        Long userId = SecurityUtils.getCurrentUserId();

        FileQueryDTO queryDTO = new FileQueryDTO();
        queryDTO.setPageNum(pageNum);
        queryDTO.setPageSize(pageSize);
        queryDTO.setBizModule(BizModule.AI_KNOWLEDGE.getCode());  // 固定为知识库模块
        if (keyword != null && !keyword.isEmpty()) {
            queryDTO.setKeyword(keyword.trim());
        }

        IPage<FileVO> page = fileService.listUserFiles(userId, queryDTO);
        return Result.success(page);
    }

    /**
     * 下载/访问文件
     *
     * @param fileId   文件ID
     * @param response HTTP响应
     * @return 文件资源
     */
    @GetMapping("/download/{fileId}")
    public ResponseEntity<Resource> download(@PathVariable Long fileId, HttpServletResponse response) {
        // 1. 获取文件对象
        File file = fileService.getFile(fileId);
        FileSystemResource resource = new FileSystemResource(file);

        // 2. 校验资源是否存在（文件不存在则返回404）
        if (!resource.exists()) {
            return ResponseEntity.notFound().build();
        }

        // 4. 构建HTTP响应头（文件下载的核心配置，决定浏览器如何处理文件）
        HttpHeaders headers = new HttpHeaders();
        // 4.1 设置响应体的媒体类型：二进制流（通用类型，支持所有文件格式）
        headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
        // 4.2 设置下载的文件名，让浏览器出发【保存文件】弹窗
        headers.setContentDispositionFormData("attachment", file.getName());
        // 4.3 设置响应体的文件大小（可选：部分浏览器会显示下载进度）
        headers.setContentLength(file.length());

        // 5. 构建返回ResponseEntity：200成功状态 + 自定义响应头 + 文件资源体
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
        // 0. 权限验证：确保用户只能访问自己的文件（可选，如果需要更严格的权限控制）
        // Long currentUserId = SecurityUtils.getCurrentUserId();
        // FileVO fileVO = fileService.getFileInfo(fileId);
        // if (!fileVO.getUserId().equals(currentUserId)) {
        //     return ResponseEntity.status(403).build();
        // }
        
        // 1. 查询文件
        File file = fileService.getFile(fileId);
        if (file == null) {
            log.warn("文件预览失败，文件ID：{} 不存在", fileId);
            return ResponseEntity.notFound().build();
        }

        // 2. 封装为Spring资源，校验存在性和可读性
        FileSystemResource resource = new FileSystemResource(file);
        if (!resource.exists() || !resource.isReadable()) {
            log.error("文件预览失败，文件ID：{} 不存在或不可读，路径：{}", fileId, file.getAbsolutePath());
            return ResponseEntity.notFound().build();
        }

        // 3. 探测文件真实MIME类型
        String contentType;
        try {
            contentType = Files.probeContentType(file.toPath());
            if (contentType == null) {
                log.warn("文件预览，MIME类型探测为null，文件ID：{}，路径：{}", fileId, file.getAbsolutePath());
                contentType = MediaType.APPLICATION_OCTET_STREAM_VALUE;
            } else {
                log.debug("文件预览，探测到MIME类型：{}，文件ID：{}", contentType, fileId);
            }

        } catch (IOException e) {
            log.error("文件预览失败，MIME类型探测异常，文件ID：{}，路径：{}", fileId, file.getAbsolutePath(), e.getMessage());
            contentType = MediaType.APPLICATION_OCTET_STREAM_VALUE;
        }

        // 4. 构建预览专属响应头
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.parseMediaType(contentType));
        headers.setContentLength(file.length());

        // 5. 返回响应体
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
        // ★1. 查询文件VO元信息（而非原生File），核心是获取缩略图URL（数据库存储的元信息）
        FileVO fileVO = fileService.getFileInfo(fileId);

        // ★2. 第一层兜底：检查是否有缩略图URL（数据库中未生成/未存储缩略图，直接返回原图）
        if (fileVO.getThumbnailUrl() == null || fileVO.getThumbnailUrl().isEmpty()) {
            return access(fileId); // 直接调用已有的preview接口，复用原图预览逻辑，无重复代码
        }

        // ★3. 解析缩略图URL，提取服务器本地的实际存储路径
        // 约定URL格式：/api/files/thumbnails/2026/01/26/uuid_thumb.jpg
        // String thumbnailUrl = fileVO.getThumbnailUrl();
        // 直接从数据库获取缩略图路径
        File thumbnailFile = fileService.getThumbnailFile(fileId);

        // String path = thumbnailUrl.replace("/api/files/thumbnails/", ""); // 剔除接口前缀，得到相对路径

        // ★4. 构建缩略图的本地File对象（需和文件上传/缩略图生成的存储路径一致）
        // File thumbnailFile = new File("E:/A_TXY/life-manager/uploads/thumbnails/" + path);

        // ★5. 第二层兜底：缩略图URL存在但本地文件丢失（如磁盘删除），仍返回原图
        if (!thumbnailFile.exists()) {
            return access(fileId);
        }

        // 👇以下都是复用预览接口的基础逻辑，仅MIME兜底改为图片专属👇
        // 封装为Spring文件资源
        Resource resource = new FileSystemResource(thumbnailFile);

        // 探测MIME类型，缩略图都是图片，兜底为image/jpeg（适配所有图片格式）
        String contentType;
        try {
            contentType = Files.probeContentType(thumbnailFile.toPath());
            if (contentType == null) {
                contentType = "image/jpeg"; // 预览接口兜底为通用流，这里固定图片类型
            }
        } catch (IOException e) {
            contentType = "image/jpeg";
        }

        // 构建响应头：设置图片MIME类型+文件大小
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.parseMediaType(contentType));
        headers.setContentLength(thumbnailFile.length());

        // 返回缩略图资源，浏览器直接预览（和图片预览逻辑一致）
        return ResponseEntity.ok()
                .headers(headers)
                .body(resource);

    }
}
