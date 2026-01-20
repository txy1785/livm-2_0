package com.yct.livm.web.admin.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.SysRoleMenu;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 19:08
 * @Description:
 */
public interface ISysRoleMenuService extends IService<SysRoleMenu> {

    /**
     * 根据角色id获取菜单ID
     * @param roleId 角色ID
     * return
     */
    List<Long> queryMenuIdListByRoleId(Long roleId);
}
