package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.NoteCreateDTO;
import com.yct.livm.common.model.dto.NoteUpdateDTO;
import com.yct.livm.common.model.pojo.SysNote;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.mapper.SysNoteMapper;
import com.yct.livm.web.front.service.ISysFolderService;
import com.yct.livm.web.front.service.ISysNoteService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 14:59
 * @Description:
 */
@Service
public class SysNoteServiceImpl extends ServiceImpl<SysNoteMapper, SysNote>
        implements ISysNoteService {

    @Autowired
    private ISysFolderService folderService;

    @Override
    public IPage<SysNote> pageNotes(Long folderId, Integer pageNum, Integer pageSize) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Page<SysNote> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<SysNote> queryWrapper = new LambdaQueryWrapper<>();
        // 构建查询条件
        queryWrapper.eq(SysNote::getUserId, userId)
                .eq(SysNote::getFolderId, folderId)
                .eq(SysNote::getDelFlag, 0)
                .orderByDesc(SysNote::getUpdateTime);

        return this.page(page, queryWrapper);
    }

    @Override
    public SysNote getDetail(Long id) {
        // 验证用户是否登录
        Long userId = SecurityUtils.requireCurrentUserId();

        SysNote sysNote = this.lambdaQuery()
                .eq(SysNote::getUserId, userId)
                .eq(SysNote::getDelFlag, 0)
                .eq(SysNote::getId, id)
                .one();

        if (sysNote == null) {
            throw new BusinessException(ResultCode.NOTE_NOT_FOUND);
        }

        return sysNote;
    }

    @Override
    public Long createNote(NoteCreateDTO dto) {
        // 1. 验证用户是否登录
        Long userId = SecurityUtils.requireCurrentUserId();

        // 2. 验证用户创建笔记的文件夹是否存在且属于自己
        folderService.checkFolderOwned(dto.getFolderId(), userId);

        // 3. 构建创建对象
        SysNote note = new SysNote();
        // 3.1 复制属性
        BeanUtils.copyProperties(dto, note);
        // 3.2 确保创建的笔记是自己的
        note.setUserId(userId);

        // 4. 保存到数据库
        this.save(note);

        // 5. 返回保存对象ID
        return note.getId();
    }

    @Override
    public boolean updateNote(Long id, NoteUpdateDTO dto) {
        // 复用上面的代码，省略验证登录和笔记是否存在且属于自己
        SysNote note = this.getDetail(id);

        // 如果修改了文件夹，检查新文件夹是否存在且属于当前用户
        if (dto.getFolderId() != null && !dto.getFolderId().equals(note.getFolderId())) {
            folderService.checkFolderOwned(dto.getFolderId(), note.getUserId());
        }

        // 构建更新对象
        SysNote upDataNote = new SysNote();
        BeanUtils.copyProperties(dto, upDataNote);

        // 确保id和userId正确
        upDataNote.setId(id);
        boolean success = this.updateById(upDataNote);
        return success;
    }

    @Override
    public boolean logicDeleteById(Long id) {
        this.getDetail(id);
        return this.removeById(id);
    }

    @Override
    public IPage<SysNote> getDetailByTitle(String title, Integer pageNum, Integer pageSize) {
        // 验证用户是否登录
        Long userId = SecurityUtils.getCurrentUserId();

        Page<SysNote> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<SysNote> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(SysNote::getUserId, userId)
                .eq(SysNote::getDelFlag, 0)
                .like(SysNote::getTitle, title)
                .orderByDesc(SysNote::getUpdateTime);
        return this.page(page, queryWrapper);
    }
}
