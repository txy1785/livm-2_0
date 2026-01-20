package com.yct.livm.web.admin.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.model.pojo.SysRoleMenu;
import com.yct.livm.web.admin.mapper.SysRoleMenuMapper;
import com.yct.livm.web.admin.service.ISysRoleMenuService;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 19:09
 * @Description:
 */
@Service
public class SysRoleMenuServiceImpl extends ServiceImpl<SysRoleMenuMapper, SysRoleMenu>
        implements ISysRoleMenuService {


    @Override
    public List<Long> queryMenuIdListByRoleId(Long roleId) {
        return lambdaQuery()
                .select(SysRoleMenu::getMenuId)
                .eq(SysRoleMenu::getRoleId, roleId)
                .list()
                .stream()
                .map(SysRoleMenu::getMenuId)
                .collect(Collectors.toList());
    }
}
