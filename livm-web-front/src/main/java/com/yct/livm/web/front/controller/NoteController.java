package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.yct.livm.common.model.dto.NoteCreateDTO;
import com.yct.livm.common.model.dto.NoteUpdateDTO;
import com.yct.livm.common.model.pojo.SysNote;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.front.service.ISysNoteService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 15:26
 * @Description:
 */
@RestController
@RequestMapping("/front/notes")
@Validated
public class NoteController {

    @Autowired
    private ISysNoteService noteService;

    /**
     * 分页获取笔记
     * @param folderId
     * @param pageNum
     * @param pageSize
     * @return
     */
    @GetMapping
    public Result<IPage<SysNote>> list(@RequestParam Long folderId,
                                       @RequestParam(defaultValue="1") Integer pageNum,
                                       @RequestParam(defaultValue="10") Integer pageSize){
        return Result.success(noteService.pageNotes(folderId,pageNum,pageSize));
    }

    /**
     * 获取笔记详情
     * @param id
     * @return
     */
    @GetMapping("/{id}")
    public Result<SysNote> detail(@PathVariable Long id){
        return Result.success(noteService.getDetail(id));
    }

    /**
     * 创建笔记
     * @param dto
     * @return
     */
    @PostMapping
    public Result<Long> add(@Valid @RequestBody NoteCreateDTO dto){
        return Result.success(noteService.createNote(dto));
    }

    @PutMapping("/{id}")
    public Result<Boolean> update(@PathVariable Long id,@Valid @RequestBody NoteUpdateDTO dto){
        return Result.success(noteService.updateNote(id,dto));
    }

    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id){
        return Result.success(noteService.logicDeleteById(id));
    }
}
