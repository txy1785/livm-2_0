package com.yct.livm.web.admin.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.MenuDTO;
import com.yct.livm.common.model.dto.UpDataMenuDTO;
import com.yct.livm.common.model.pojo.SysMenu;
import com.yct.livm.common.model.vo.MenuVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.admin.mapper.SysMenuMapper;
import com.yct.livm.web.admin.service.ISysMenuService;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:02
 * @Description: 菜单服务实现类
 */
@Service
public class SysMenuServiceImpl extends ServiceImpl<SysMenuMapper, SysMenu> implements ISysMenuService {

    @Override
    public Long createMenu(MenuDTO menuDTO) {
        // 1. 创建菜单对象
        SysMenu menu = new SysMenu();
        // 复制已有属性
        BeanUtils.copyProperties(menuDTO, menu);

        // TODO 创建菜单是否要确定菜单编码唯一

        // 2. 设置默认值
        // 2.1 默认为顶级菜单
        if (menuDTO.getParentId() == null) {
            menu.setParentId(0L);
        }
        // 2.2 默认显示
        if (menuDTO.getVisible() == null) {
            menu.setVisible(1);
        }
        // 2.3 默认启用
        if (menuDTO.getStatus() == null) {
            menu.setStatus(1);
        }

        // 3. 保存菜单
        this.save(menu);

        return menu.getId();
    }

    @Override
    public boolean updateMenu(UpDataMenuDTO upDataMenuDTO) {

        // 1. 检查菜单是否存在
        this.getByMenuId(upDataMenuDTO.getId());

        // 2. 检查是否将父菜单设置为自己或自己的子菜单（防止循环引用）
        if (upDataMenuDTO.getParentId() != null && upDataMenuDTO.getParentId().equals(upDataMenuDTO.getId())) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "不能将父菜单设置为自己");
        }

        // 3. 复制属性
        SysMenu upDataMenu = new SysMenu();
        BeanUtils.copyProperties(upDataMenuDTO, upDataMenu);

        // 4. 更新菜单
        return this.updateById(upDataMenu);
    }

    @Override
    public boolean hasChildren(Long menuId) {
        return lambdaQuery()
                .eq(SysMenu::getParentId, menuId)
                .eq(SysMenu::getDelFlag, 0)
                .count() > 0;
    }

    @Override
    public List<MenuVO> buildMenuTree() {
        return buildMenuTreeByParentId(0L);
    }

    @Override
    public List<MenuVO> buildMenuTreeByParentId(Long parentId) {

        // 1. 查询所有未删除的菜单
        List<SysMenu> allMenus = lambdaQuery()
                .eq(SysMenu::getDelFlag, 0)
                .orderByAsc(SysMenu::getSort)
                .orderByAsc(SysMenu::getCreateTime)
                .list();

        // 2. 转换为VO
        List<MenuVO> menuVOList = allMenus.stream()
                .map(this::convertToVO)
                .collect(Collectors.toList());

        // 3. 构建树形结构
        return this.buildTree(menuVOList, parentId);
    }

    @Override
    public IPage<SysMenu> pageMenus(Integer pageNum, Integer pageSize, String menuName, Integer menuType, Integer status) {
        Page<SysMenu> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<SysMenu> wrapper = new LambdaQueryWrapper<>();

        // 条件查询
        if (menuName != null && !menuName.isEmpty()) {
            wrapper.like(SysMenu::getMenuName, menuName);
        }
        if (menuType != null) {
            wrapper.eq(SysMenu::getMenuType, menuType);
        }
        if (status != null) {
            wrapper.eq(SysMenu::getStatus, status);
        }

        // 只查询未删除的记录
        wrapper.eq(SysMenu::getDelFlag, 0);
        // 按排序字段和创建时间排序
        wrapper.orderByAsc(SysMenu::getSort);
        wrapper.orderByAsc(SysMenu::getCreateTime);

        return page(page, wrapper);
    }

    @Override
    public SysMenu getByMenuId(Long id) {
        SysMenu menu = this.getById(id);
        if (menu == null || menu.getDelFlag() == 1) {
            throw new BusinessException(ResultCode.MENU_NOT_FOUND);
        }
        return menu;
    }

    @Override
    public Boolean logicDeleteById(Long id) {
        // 1. 检查菜单存在并没有被删除
        this.getByMenuId(id);

        // 2. 检查菜单下是否存在没有删除的子菜单
        if (this.hasChildren(id)) {
            throw new BusinessException(ResultCode.MENU_HAS_CHILDREN);
        }

        // 3. 执行删除
        return this.removeById(id);
    }

    @Override
    public Boolean updateMenuStatus(Long id, Integer status) {
        // 1. 检查菜单是否存在并没有被删除
        this.getByMenuId(id);

        // TODO 需要考虑关闭父菜单的子菜单问题吗？

        // 2. 创建更新对象
        SysMenu upDataMenu = new SysMenu();
        upDataMenu.setId(id);
        upDataMenu.setStatus(status);

        // 3. 更新状态并返回
        return this.updateById(upDataMenu);


    }

    /**
     * 构建树形结构（递归）
     * @param menuList
     * @param parentId
     * @return
     */
    private List<MenuVO> buildTree(List<MenuVO> menuList, Long parentId) {

        ArrayList<MenuVO> result = new ArrayList<>();

        for (MenuVO menu : menuList) {
            if (menu.getParentId().equals(parentId)) {
                // 递归查找子菜单
                List<MenuVO> children = buildTree(menuList, menu.getId());
                menu.setChildren(children);
                result.add(menu);
            }
        }

        return result;
    }

    /**
     * 实体转VO
     * @param menu
     * @return
     */
    private MenuVO convertToVO(SysMenu menu) {
        MenuVO vo = new MenuVO();
        BeanUtils.copyProperties(menu, vo);
        return vo;
    }
}
