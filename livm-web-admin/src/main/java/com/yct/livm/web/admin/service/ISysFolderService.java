package com.yct.livm.web.admin.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.FolderCreateDTO;
import com.yct.livm.common.model.dto.FolderUpdateDTO;
import com.yct.livm.common.model.pojo.SysFolder;
import com.yct.livm.common.model.vo.FolderNodeVO;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 10:16
 * @Description:
 */
public interface ISysFolderService extends IService<SysFolder> {

    /**
     * 根据父id查询子文件夹
     * @param parentId 父文件夹ID
     * @return 集合
     */
    List<FolderNodeVO> listChildren(Long parentId);

    /**
     * 创建文件夹
     * @param dto 文件夹对象
     * @return 新建的文件夹对象ID
     */
    Long createFolder(FolderCreateDTO dto);

    /**
     * 更新文件夹
     * @param id
     * @param dto
     * @return
     */
    boolean updateFolder(Long id, FolderUpdateDTO dto);

    /**
     * 删除文件夹
     * @param id
     * @return
     */
    boolean logicDeleteById(Long id);

    /**
     * 检查文件夹是否属于当前用户（供 NoteService 调用）
     */
    void checkFolderOwned(Long folderId, Long userId);

    /**
     * 根据ID获取文件夹
     * @param id 文件夹id
     * @return 文件夹对象
     */
    SysFolder getFolderById(Long id);

}
