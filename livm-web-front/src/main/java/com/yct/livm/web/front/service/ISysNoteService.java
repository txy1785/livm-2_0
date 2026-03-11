package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.NoteCreateDTO;
import com.yct.livm.common.model.dto.NoteUpdateDTO;
import com.yct.livm.common.model.pojo.SysNote;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 14:58
 * @Description:
 */
public interface ISysNoteService extends IService<SysNote> {

    /**
     * 分页获取笔记
     * @param folderId
     * @param pageNum
     * @param pageSize
     * @return
     */
    IPage<SysNote> pageNotes(Long folderId, Integer pageNum, Integer pageSize);

    /**
     * 查询笔记详情
     * @param id
     * @return
     */
    SysNote getDetail(Long id);

    /**
     * 创建笔记
     * @param dto
     * @return
     */
    Long createNote(NoteCreateDTO dto);

    /**
     * 更新笔记
     * @param id
     * @param dto
     * @return
     */
    boolean updateNote(Long id, NoteUpdateDTO dto);

    /**
     * 逻辑删除笔记
     * @param id
     * @return
     */
    boolean logicDeleteById(Long id);

    /**
     * 根据标题查询笔记
     * @param title
     * @return
     */
    IPage<SysNote> getDetailByTitle(String title, Integer pageNum, Integer pageSize);
}
