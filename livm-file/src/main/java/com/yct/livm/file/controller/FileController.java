package com.yct.livm.file.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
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
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;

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
            @RequestParam(required = false) String fileType
    ) {
        Long userId = SecurityUtils.getCurrentUserId();
        // TODO 构建查询对象
        FileQueryDTO queryDTO = new FileQueryDTO();
        queryDTO.setPageNum(pageNum);
        queryDTO.setPageSize(pageSize);
        if (fileType != null) {
            queryDTO.setFileType(fileType);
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

    


}
