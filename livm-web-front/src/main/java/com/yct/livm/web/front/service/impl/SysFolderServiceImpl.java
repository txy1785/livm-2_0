package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.FolderCreateDTO;
import com.yct.livm.common.model.dto.FolderUpdateDTO;
import com.yct.livm.common.model.pojo.SysFolder;
import com.yct.livm.common.model.vo.FolderNodeVO;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.mapper.SysFolderMapper;
import com.yct.livm.web.front.mapper.SysNoteMapper;
import com.yct.livm.web.front.service.ISysFolderService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 10:19
 * @Description:
 */
@Service
public class SysFolderServiceImpl extends ServiceImpl<SysFolderMapper, SysFolder>
        implements ISysFolderService {

    @Autowired
    private SysNoteMapper noteMapper;

    @Override
    public List<FolderNodeVO> listChildren(Long parentId) {
        Long userId = SecurityUtils.requireCurrentUserId();
        List<SysFolder> list = this.lambdaQuery()
                .eq(SysFolder::getUserId, userId)
                .eq(SysFolder::getParentId, parentId)
                .eq(SysFolder::getDelFlag, 0)
                .orderByAsc(SysFolder::getSort)
                .orderByDesc(SysFolder::getCreateTime)
                .list();
        return list.stream().map(this::toVO).collect(Collectors.toList());
    }

    @Override
    public Long createFolder(FolderCreateDTO dto) {
        // 1. 检查用户是否登录
        Long userid = SecurityUtils.requireCurrentUserId();

        // 2. 检查父文件夹是否存在且属于当前用户
        if (!dto.getParentId().equals(0L)) {
            checkFolderExistsAndOwned(dto.getParentId(), userid);
        }

        // 3. 复制属性
        SysFolder sysFolder = new SysFolder();
        BeanUtils.copyProperties(dto, sysFolder);

        // 4. 确保创建的文件夹属于该用户
        sysFolder.setUserId(userid);

        // 5. 存储
        this.save(sysFolder);

        // 6. 返回新增的文件夹id
        return sysFolder.getId();

    }

    @Override
    public boolean updateFolder(Long id, FolderUpdateDTO dto) {
        // 1.检查用户是否登录
        Long userId = SecurityUtils.requireCurrentUserId();

        // 2.检查更新文件夹是否属于该用户
        SysFolder folder = this.checkFolderExistsAndOwned(id, userId);

        // 3.如果修改了父文件夹，检查新父文件夹是否存在
        if (dto.getParentId() != null && !dto.getParentId().equals(folder.getParentId())) {
            // 3.1 拿到的旧文件夹父文件夹ID不等于要修改的信息的文件夹的父文件夹id，意味着在迁移文件夹到别的文件夹
            if (!dto.getParentId().equals(0L)) {
                // 3.2 再次检查目标父文件夹是否属于用户自己的
                checkFolderExistsAndOwned(dto.getParentId(), userId);
            }

            // 3.3检查是否会产生循环引用
            checkCircularReference(id, dto.getParentId(), userId);
        }

        // 4.复制属性
        SysFolder updateFolder = new SysFolder();
        BeanUtils.copyProperties(dto, updateFolder);
        updateFolder.setId(id);
        // 5.执行更新
        boolean success = this.updateById(updateFolder);
        // 6.返回结果
        return success;
    }

    @Override
    public boolean logicDeleteById(Long id) {
        // 1.判断用户是否登录
        Long userId = SecurityUtils.requireCurrentUserId();

        // 2.检查文件夹是否存在且属于当前用户
        SysFolder folder = this.checkFolderExistsAndOwned(id, userId);

        // 3.检查是否有子文件夹
        Long childFolderCount = this.lambdaQuery()
                .eq(SysFolder::getUserId, userId)
                .eq(SysFolder::getParentId, id) // 有父ID等于Id的就是该文件夹的子文件夹
                .eq(SysFolder::getDelFlag, 0)
                .count();

        // 3.1
        if (childFolderCount > 0) {
            throw new BusinessException(ResultCode.FOLDER_IN_FOLDER_USE);
        }

        // 4.检查是否有笔记
        // TODO 实现笔记业务后来完成
        if (noteMapper.selectByFolderId(id, userId) > 0) {
            throw new BusinessException(ResultCode.FOLDER_IN_NOTE_USE);
        }

        // 6.逻辑删除
        boolean success = this.removeById(id);

        return success;
    }

    @Override
    public void checkFolderOwned(Long folderId, Long userId) {
        this.checkFolderExistsAndOwned(folderId, userId);
    }

    @Override
    public SysFolder getFolderById(Long id) {
        SysFolder folder = this.getById(id);
        if (folder == null || folder.getDelFlag().equals(1)) {
            throw new BusinessException(ResultCode.FOLDER_NOT_FOUND);
        }
        return folder;
    }

    // pojo转vo
    private FolderNodeVO toVO(SysFolder pojo) {
        FolderNodeVO vo = new FolderNodeVO();
        BeanUtils.copyProperties(pojo, vo);
        return vo;
    }

    /**
     * 检查文件夹是否存在且属于当前用户
     */
    private SysFolder checkFolderExistsAndOwned(Long folderId, Long userId) {
        SysFolder folder = this.getFolderById(folderId);
        if (!folder.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FOLDER_FORBIDDEN);
        }
        return folder;
    }

    /**
     * 检查循环引用（移动文件夹时不能移到自己的子文件夹中）
     */
    private void checkCircularReference(Long folderId, Long newParentId, Long userId) {
        // 1. 初始化当前遍历的父ID为目标父ID（从目标位置开始向上查）
        Long currentParentId = newParentId;

        // 2. 循环遍历：只要当前父ID不为null，且不是根目录（0），就继续向上查
        while (currentParentId != null && !currentParentId.equals(0L)) {
            // 3. 核心校验：如果当前遍历的父ID等于要移动的文件夹ID → 存在循环引用
            if (currentParentId.equals(folderId)) {
                throw new BusinessException("不能将文件夹移动到其子文件夹中");
            }

            // 4. 查询当前父文件夹的「上级父ID」（继续向上找）
            SysFolder parent = this.lambdaQuery() // MyBatis-Plus的Lambda查询
                    .select(SysFolder::getParentId) // 只查parentId字段，性能更高
                    .eq(SysFolder::getId, currentParentId) // 查当前父文件夹
                    .eq(SysFolder::getUserId, userId) // 仅查当前用户的文件夹（数据隔离）
                    .eq(SysFolder::getDelFlag, 0) // 仅查未被逻辑删除的文件夹
                    .one(); // 查单条记录

            // 5. 更新当前父ID为“上级父ID”，继续循环
            currentParentId = parent != null ? parent.getParentId() : null;
        }
    }
}
