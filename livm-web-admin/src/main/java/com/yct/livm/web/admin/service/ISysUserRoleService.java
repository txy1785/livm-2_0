package com.yct.livm.web.admin.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.SysUserRole;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:54
 * @Description:
 */
public interface ISysUserRoleService extends IService<SysUserRole> {

    /**
     * 根据用户id获取角色id
     * @param userId
     * @return
     */
    List<Long> queryRoleIdListByUserId(Long userId);
}
