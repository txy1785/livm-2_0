package com.yct.livm.web.admin.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.MenuDTO;
import com.yct.livm.common.model.dto.UpDataMenuDTO;
import com.yct.livm.common.model.pojo.SysMenu;
import com.yct.livm.common.model.vo.MenuVO;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:01
 * @Description: 菜单服务接口
 */
public interface ISysMenuService extends IService<SysMenu> {

    /**
     * 创建菜单
     * @param menuDTO 菜单DTO
     * @return 菜单ID
     */
    Long createMenu(MenuDTO menuDTO);

    /**
     * 更新菜单
     * @param upDataMenuDTO 菜单DTO
     * @return 是否成功
     */
    boolean updateMenu(UpDataMenuDTO upDataMenuDTO);

    /**
     * 检查菜单是否有子菜单
     * @param menuId 菜单ID
     * @return 是否有子菜单
     */
    boolean hasChildren(Long menuId);

    /**
     * 构建菜单树形结构
     * @return 菜单树
     */
    List<MenuVO> buildMenuTree();

    /**
     * 根据父菜单ID构建子树
     * @param parentId 父菜单ID
     * @return 子树
     */
    List<MenuVO> buildMenuTreeByParentId(Long parentId);
}
