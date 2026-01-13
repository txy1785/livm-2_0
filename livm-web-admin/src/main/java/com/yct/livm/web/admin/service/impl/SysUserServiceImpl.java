package com.yct.livm.web.admin.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.model.pojo.SysUser;
import com.yct.livm.web.admin.mapper.SysUserMapper;
import com.yct.livm.web.admin.service.ISysUserService;
import org.springframework.stereotype.Service;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:01
 * @Description:
 */
@Service
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements ISysUserService {
    // ServiceImpl已实现基础CRUD方法
    // 如需自定义业务逻辑，可在此添加方法
}