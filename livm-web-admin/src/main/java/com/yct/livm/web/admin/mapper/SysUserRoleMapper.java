package com.yct.livm.web.admin.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.SysUserRole;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:55
 * @Description:
 */
@Mapper
public interface SysUserRoleMapper extends BaseMapper<SysUserRole> {

    /**
     * 根据用户id获取角色id列表
     * @param userId 用户ID
     * @return 该用户关联的所有角色ID列表
     */
    @Select("select role_id from sys_user_role where user_id = #{userId}")
    List<Long> selectRoleIdListByUserId(@Param("userId") Long userId);

    @Select("select role_code from sys_user_role where id in #{ids}")
    List<String> selectRoleCodeListById(@Param("ids") List ids);
}
