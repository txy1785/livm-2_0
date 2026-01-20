package com.yct.livm.web.admin.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.SysRoleMenu;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 19:08
 * @Description:
 */
@Mapper
public interface SysRoleMenuMapper extends BaseMapper<SysRoleMenu> {
    /**
     * 根据角色id获取菜单id列表
     * @param roleId 角色ID
     * @return 该角色关联的所有菜单ID列表
     */
    @Select("select menu_id from sys_role_menu where role_id = #{roleId}")
    List<Long> selectMenuIdListByRoleId(@Param("roleId") Long roleId);

    @Select("select menu_code from sys_role_menu id in #{ids}")
    List<String> selectMenuCodeByIds(@Param("ids") List<Long> ids);
}
