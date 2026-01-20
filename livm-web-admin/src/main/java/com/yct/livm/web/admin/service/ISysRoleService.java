package com.yct.livm.web.admin.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.RoleDTO;
import com.yct.livm.common.model.dto.UpDataRoleDTO;
import com.yct.livm.common.model.pojo.SysRole;
import com.yct.livm.common.model.pojo.SysUser;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:01
 * @Description: 角色服务接口
 */
public interface ISysRoleService extends IService<SysRole> {
    /**
     * 创建角色
     * @param roleDTO 角色DTO
     * @return 角色ID
     */
    Long createRole(RoleDTO roleDTO);

    /**
     * 更新角色
     * @param roleDTO 角色DTO
     * @return 是否成功
     */
    boolean updateRole(UpDataRoleDTO roleDTO);

    /**
     * 根据角色编码查询角色
     * @param roleCode 角色编码
     * @return 角色信息
     */
    SysRole getByRoleCode(String roleCode);

    /**
     * 检查角色编码是否存在
     * @param roleCode 角色编码
     * @param excludeId 排除的角色ID（用于更新时检查）
     * @return 是否存在
     */
    boolean existsByRoleCode(String roleCode, Long excludeId);

    /**
     * 检查角色是否被使用
     * @param roleId 角色ID
     * @return 是否被使用
     */
    boolean isRoleInUse(Long roleId);

    /**
     * 获取所有启用的角色列表
     * @return 角色列表
     */
    List<SysRole> getAllEnabledRoles();

    /**
     * 分页查询角色列表
     * @param pageNum 页码
     * @param pageSize 每页条数
     * @param roleName 角色名（可选）
     * @param roleCode 角色编码（可选）
     * @param status 状态（可选）
     */
    IPage<SysRole> pageRoles(Integer pageNum, Integer pageSize, String roleName, String roleCode, Integer status);

    /**
     * 根据ID查询角色
     * @param id 角色ID
     * @return 角色对象
     */
    SysRole getByRoleId(Long id);

    /**
     * 删除角色（逻辑删除）
     * @param id 角色ID
     * @return
     */
    boolean logicDeleteById(Long id);

    /**
     *
     * @param id 角色ID
     * @param status 角色状态
     * @return
     */
    Boolean updateRoleStatus(Long id, Integer status);

    /**
     * 获取角色的菜单ID列表
     */
    List<Long> getRoleMenuIds(Long roleId);

    /**
     * 获取角色的菜单编码列表
     */
    List<String> getRoleMenuCodes(Long roleId);
}
