package com.yct.livm.web.admin.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.model.pojo.SysUserRole;
import com.yct.livm.web.admin.mapper.SysUserRoleMapper;
import com.yct.livm.web.admin.service.ISysUserRoleService;

import java.util.List;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:56
 * @Description:
 */
public class SysUserRoleServiceImpl extends ServiceImpl<SysUserRoleMapper, SysUserRole>
        implements ISysUserRoleService {


    @Override
    public List<Long> queryRoleIdListByUserId(Long userId) {
        return lambdaQuery()
                // 1. 指定只查询 roleId 字段（减少数据库返回的数据量）
                .select(SysUserRole::getRoleId)
                .eq(SysUserRole::getUserId, userId)
                .list() // 2. 返回 List<SysUserRole>（仅 roleId 有值，其他字段为 null）
                .stream()
                .map(SysUserRole::getRoleId) // 3. 提取每个实体的 roleId
                .collect(Collectors.toList()); // 4. 转换为 List<Long>
    }
}
