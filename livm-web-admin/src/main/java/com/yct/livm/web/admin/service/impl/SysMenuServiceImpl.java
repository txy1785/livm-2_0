package com.yct.livm.web.admin.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.MenuDTO;
import com.yct.livm.common.model.dto.UpDataMenuDTO;
import com.yct.livm.common.model.pojo.SysMenu;
import com.yct.livm.common.model.vo.MenuVO;
import com.yct.livm.web.admin.mapper.SysMenuMapper;
import com.yct.livm.web.admin.service.ISysMenuService;
import org.springframework.beans.BeanUtils;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:02
 * @Description: 菜单服务实现类
 */
public class SysMenuServiceImpl extends ServiceImpl<SysMenuMapper, SysMenu> implements ISysMenuService {
    @Override
    public Long createMenu(MenuDTO menuDTO) {
        // 1. 创建菜单对象
        SysMenu menu = new SysMenu();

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
        SysMenu exitsMenu = this.getById(upDataMenuDTO.getId());
        if (exitsMenu == null) {
            throw new BusinessException(ResultCode.MENU_NOT_FOUND);
        }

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
        return false;
    }

    @Override
    public List<MenuVO> buildMenuTree() {
        return List.of();
    }

    @Override
    public List<MenuVO> buildMenuTreeByParentId(Long parentId) {
        return List.of();
    }
}
