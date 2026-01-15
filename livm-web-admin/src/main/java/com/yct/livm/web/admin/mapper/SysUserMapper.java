package com.yct.livm.web.admin.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.SysUser;
import org.apache.ibatis.annotations.Mapper;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:02
 * @Description: 用户Mapper接口
 */
@Mapper
public interface SysUserMapper extends BaseMapper<SysUser> {
    // BaseMapper已提供基础CRUD方法
    // 如需自定义SQL，可在此添加方法
}
