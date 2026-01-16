package com.yct.livm.web.admin.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.MenuDTO;
import com.yct.livm.common.model.dto.UpDataMenuDTO;
import com.yct.livm.common.model.pojo.SysMenu;
import com.yct.livm.common.model.vo.MenuVO;
import com.yct.livm.common.model.vo.Result;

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

    /**
     * 分页查询用户列表
     * @param pageNum 页码
     * @param pageSize 每页条数
     * @param menuName 菜单名（可选）
     * @param menuType 菜单类型（可选）
     * @param status 状态（可选）
     */
    IPage<SysMenu> pageMenus(Integer pageNum, Integer pageSize, String menuName, Integer menuType, Integer status);

    /**
     * 根据ID查询菜单
     * @param id 菜单ID
     * @return
     */
    SysMenu getByMenuId(Long id);

    /**
     * 逻辑删除菜单
     * @param id 菜单id
     * @return
     */
    Boolean logicDeleteById(Long id);

    /**
     * 更新菜单状态
     * @param id 菜单ID
     * @param status 新状态（0-禁用，1-启用）
     * @return 是否成功
     */
    Boolean updateMenuStatus(Long id, Integer status);
}
