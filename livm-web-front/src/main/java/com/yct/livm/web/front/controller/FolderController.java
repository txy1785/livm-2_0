package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.FolderCreateDTO;
import com.yct.livm.common.model.dto.FolderUpdateDTO;
import com.yct.livm.common.model.pojo.SysFolder;
import com.yct.livm.common.model.vo.FolderNodeVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.front.service.ISysFolderService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 13:51
 * @Description:
 */
@RestController
@RequestMapping("/front/folders")
@Validated
public class FolderController {
    @Autowired
    private ISysFolderService folderService;

    @GetMapping("/children")
    public Result<List<FolderNodeVO>> listChildren(
            @RequestParam(defaultValue = "0") @NotNull(message = "父文件夹ID不能为空") Long parentId) {
        List<FolderNodeVO> list = folderService.listChildren(parentId);
        return Result.success(list);
    }

    @GetMapping("/{id}")
    public Result<FolderNodeVO> getFolder(@PathVariable Long id) {
        SysFolder folderById = folderService.getFolderById(id);
        FolderNodeVO folderNodeVO = new FolderNodeVO();
        BeanUtils.copyProperties(folderById, folderNodeVO);
        return Result.success(folderNodeVO);
    }

    @PostMapping
    public Result<Long> createFolder(@Valid @RequestBody FolderCreateDTO dto) {
        Long folderId = folderService.createFolder(dto);
        return Result.success(folderId);
    }

    @PutMapping("/{id}")
    public Result<Boolean> updateFolder(
            @PathVariable @NotNull(message = "文件夹ID不能为空") Long id,
            @Valid @RequestBody FolderUpdateDTO dto) {
        boolean success = folderService.updateFolder(id, dto);
        return Result.success(success);
    }

    @DeleteMapping("/{id}")
    public Result<Boolean> deleteFolder(
            @PathVariable @NotNull(message = "文件夹ID不能为空") Long id) {
        boolean success = folderService.logicDeleteById(id);
        return Result.success(success);
    }
}
