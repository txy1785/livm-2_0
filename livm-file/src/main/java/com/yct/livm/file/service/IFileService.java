package com.yct.livm.file.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.enums.BizModule;
import com.yct.livm.common.model.dto.FileQueryDTO;
import com.yct.livm.common.model.dto.FileUploadDTO;
import com.yct.livm.common.model.pojo.SysFile;
import com.yct.livm.common.model.vo.FileVO;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;

/**
 * @Author: Gx
 * @Date: 2026/2/3 - 02 - 03 - 9:14
 * @Description: 文件服务接口
 */
public interface IFileService extends IService<SysFile> {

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
    Boolean deleteFile(Long fileId, Long userId);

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
    File getFile(Long fileId);

    /**
     * 获取缩略图文件
     *
     * @param fileId 文件ID
     * @return 缩略图文件
     */
    File getThumbnailFile(Long fileId);

    /**
     * 上传文件（支持指定业务模块）
     *
     * @param file 文件
     * @param userId 用户ID
     * @param bizModule 业务模块（可选，默认为 ASSET_LIB）
     * @param bizId 关联业务ID（可选）
     * @return 文件上传结果
     */
    FileUploadDTO uploadFile(MultipartFile file, Long userId, String bizModule, Long bizId);

    /**
     * 上传文件到知识库（便捷方法）
     *
     * @param file 文件
     * @param userId 用户ID
     * @return 文件上传结果
     */
    default FileUploadDTO uploadKnowledgeFile(MultipartFile file, Long userId) {
        return uploadFile(file, userId, BizModule.AI_KNOWLEDGE.getCode(), null);
    }
}
