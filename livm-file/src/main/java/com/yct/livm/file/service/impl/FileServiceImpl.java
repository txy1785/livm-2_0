package com.yct.livm.file.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.BizModule;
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
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Arrays;

/**
 * @Author: Gx
 * @Date: 2026/2/3 - 02 - 03 - 9:19
 * @Description: 文件服务实现类
 */
@Slf4j
@Service
public class FileServiceImpl extends ServiceImpl<FileMapper, SysFile> implements IFileService {

    @Autowired
    private FileStorageConfig storageConfig;

    @Autowired
    private ImageProcessor imageProcessor;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public FileUploadDTO uploadFile(MultipartFile file, Long userId) {
        // 向后兼容：调用新的重载方法，默认业务模块为 ASSET_LIB
        return uploadFile(file, userId, BizModule.ASSET_LIB.getCode(), null);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Boolean deleteFile(Long fileId, Long userId) {
        SysFile file = this.lambdaQuery()
                .eq(SysFile::getId, fileId)
                .eq(SysFile::getDelFlag, 0)
                .one();
        if (file == null) {
            throw new BusinessException("文件不存在");
        }

        if (file.getUserId() != userId) {
            throw new BusinessException("无权删除此文件");
        }

        // 逻辑删除
        boolean success = this.removeById(fileId);
        if (!success) {
            throw new BusinessException("文件删除失败，请稍后重试");
        }
        log.info("文件删除成功：fileId={}，userId={}", fileId, userId);
        return true;
    }

    @Override
    public FileVO getFileInfo(Long fileId) {
        SysFile file = this.lambdaQuery()
                .eq(SysFile::getId, fileId)
                .eq(SysFile::getDelFlag, 0)
                .one();
        if (file == null) {
            throw new BusinessException("文件不存在！！！");
        }

        FileVO fileVO = new FileVO();
        BeanUtils.copyProperties(file, fileVO);

        return fileVO;
    }

    @Override
    public IPage<FileVO> listUserFiles(Long userId, FileQueryDTO queryDTO) {
        Page<SysFile> page = new Page<>(queryDTO.getPageNum(), queryDTO.getPageSize());

        LambdaQueryWrapper<SysFile> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(SysFile:: getUserId, userId)
                .eq(SysFile:: getDelFlag, 0)
                .orderByDesc(SysFile:: getCreateTime);

        if (queryDTO.getFileType() != null && !queryDTO.getFileType().isEmpty()) {
            wrapper.eq(SysFile::getFileType, queryDTO.getFileType());
        }

        // 文件名关键字匹配
        if (queryDTO.getKeyword() != null && !queryDTO.getKeyword().isEmpty()) {
            wrapper.like(SysFile::getOriginalFilename, queryDTO.getKeyword());
        }

        // 上传时间范围过滤
        if (queryDTO.getStartTime() != null) {
            wrapper.ge(SysFile::getCreateTime, queryDTO.getStartTime());
        }
        if (queryDTO.getEndTime() != null) {
            wrapper.le(SysFile::getCreateTime, queryDTO.getEndTime());
        }

        // 业务模块过滤
        if (queryDTO.getBizModule() != null && !queryDTO.getBizModule().isEmpty()) {
            wrapper.eq(SysFile::getBizModule, queryDTO.getBizModule());
        }

        // 关联业务ID过滤
        if (queryDTO.getBizId() != null) {
            wrapper.eq(SysFile::getBizId, queryDTO.getBizId());
        }

        Page<SysFile> filePage = this.page(page, wrapper);

        // 转换为VO
        Page<FileVO> voPage = new Page<>(filePage.getCurrent(), filePage.getSize(), filePage.getTotal());
        voPage.setRecords(filePage.getRecords().stream().map(file -> {
            FileVO fileVO = new FileVO();
            BeanUtils.copyProperties(file, fileVO);
            return fileVO;
        }).toList());

        return voPage;
    }

    @Override
    public File getFile(Long fileId) {
        SysFile sysFile = this.lambdaQuery()
                .eq(SysFile::getId, fileId)
                .eq(SysFile::getDelFlag, 0)
                .one();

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

    @Override
    public File getThumbnailFile(Long fileId) {
        SysFile sysFile = this.lambdaQuery()
                .eq(SysFile::getId, fileId)
                .eq(SysFile::getDelFlag, 0)
                .one();

        if (sysFile == null || !sysFile.getThumbnailPath().isEmpty()) {
            return null;
        }

        Path thumbnailPath = Paths.get(storageConfig.getBasePath(),
                sysFile.getThumbnailPath());
        File file = thumbnailPath.toFile();

        if (!file.exists()) {
            return null;
        }
        return file;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public FileUploadDTO uploadFile(MultipartFile file, Long userId, String bizModule, Long bizId) {
        // 1.参数验证
        if (file == null || file.isEmpty()) {
            throw new BusinessException("文件不能为空");
        }

        // 2.文件大小验证
        long fileSize = file.getSize();
        if (fileSize > storageConfig.getUpload().getMaxFileSize()) {
            throw new BusinessException("文件大小超过显示：" +
                    (storageConfig.getUpload().getMaxFileSize() / 1024 / 1024) + "MB");
        }

        // 3.检测MIME类型
        String mimeType;
        try {
            mimeType = FileUtils.detectMimeType(file.getBytes(), file.getOriginalFilename());
        } catch (IOException e) {
            throw new BusinessException("文件读取失败");
        }

        // 4.判断文件类型
        FileType fileType = FileType.fromMimeType(mimeType);

        // 5.图片文件特殊处理
        if (fileType == FileType.IMAGE) {
            // 5.1 图片大小验证
            if (fileSize > storageConfig.getUpload().getMaxFileSize()) {
                throw new BusinessException("图片大小超过限制：" +
                        (storageConfig.getUpload().getMaxFileSize() / 1024 / 1024 + "MB"));
            }

            // 5.2 验证图片格式
            if (!Arrays.asList(storageConfig.getImage().getSupportedFormats()).contains(mimeType)) {
                throw new BusinessException("不支持的图片格式：" + mimeType);
            }
        }

        // 6.生成存储路径
        String originalFilename = file.getOriginalFilename();
        String storagePath = FileUtils.generateStoragePath(originalFilename);
        Path fullPath = Paths.get(storageConfig.getBasePath(), storagePath);

        // 7.确保目录存在
        try {
            FileUtils.ensureDirectoryExists(fullPath.getParent());
        } catch (IOException e) {
            log.error("创建目录失败：{}", fullPath.getParent(), e);
            throw new BusinessException("文件存储失败");
        }

        // 8.保存文件
        try {
            file.transferTo(fullPath.toFile());
        } catch (IOException e) {
            log.error("文件保存失败：{}", fullPath, e);
            throw new BusinessException("文件保存失败");
        }

        // 9.图片处理：生成缩略图
        String thumbnailPath = null;
        String thumbnailUrl = null;
        if(fileType == FileType.IMAGE) {
            try {
                thumbnailPath = imageProcessor.generaThumbnail(
                        fullPath.toFile(),
                        storagePath,
                        storageConfig
                );
                thumbnailUrl = storageConfig.getUrlPrefix() + "/thumbnail/" + thumbnailPath;
            } catch (Exception e) {
                log.error("生成缩略图失败：{}", storagePath, e);
                // 缩略图生成失败不影响主流程，记录日志即可
            }
        }

        // 10.构建访问URL
        String url = storageConfig.getUrlPrefix() + "/" + storagePath;

        // 11.设置业务模块（如果未指定，默认为 ASSET_LIB）
        if (bizModule == null || bizModule.isEmpty()) {
            bizModule = BizModule.ASSET_LIB.getCode();
        }

        // 12.保存文件记录到数据库
        SysFile sysFile = new SysFile();
        sysFile.setUserId(userId);
        sysFile.setOriginalFilename(originalFilename);
        sysFile.setStoragePath(storagePath);
        sysFile.setFileSize(fileSize);
        sysFile.setMimeType(mimeType);
        sysFile.setFileType(fileType.getCode());
        sysFile.setBizModule(bizModule);
        sysFile.setBizId(bizId);
        sysFile.setThumbnailPath(thumbnailPath);
        sysFile.setUrl(url);
        sysFile.setThumbnailUrl(thumbnailUrl);

        this.save(sysFile);

        // 13.构建返回DTO
        FileUploadDTO dto = new FileUploadDTO();
        dto.setId(sysFile.getId());
        dto.setOriginalFilename(originalFilename);
        dto.setUrl(url);
        dto.setThumbnailUrl(thumbnailUrl);
        dto.setFileSize(fileSize);
        dto.setMimeType(mimeType);
        dto.setFileType(fileType.getCode());
        dto.setBizModule(bizModule);
        dto.setBizId(bizId);

        log.info("文件上传成功：userId={}，fileId={}，bizModule={}，bizId={}，path={}", 
                userId, sysFile.getId(), bizModule, bizId, storagePath);

        return dto;
    }

    @Override
    public FileUploadDTO uploadKnowledgeFile(MultipartFile file, Long userId) {
        return uploadFile(file, userId, BizModule.AI_KNOWLEDGE.getCode(), null);
    }
}
