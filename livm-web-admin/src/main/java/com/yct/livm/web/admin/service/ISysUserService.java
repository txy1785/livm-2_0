package com.yct.livm.web.admin.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.UserDTO;
import com.yct.livm.common.model.pojo.SysUser;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:00
 * @Description:
 */
public interface ISysUserService extends IService<SysUser> {

    /**
     * 创建用户
     * @param userDTO 用户DTO
     * @return 用户ID
     */
    Long createUser(UserDTO userDTO);

    /**
     * 更新用户
     * @param userDTO 用户DTO
     * @return 是否成功
     */
    boolean updateUser(UserDTO userDTO);

    /**
     * 根据用户名查询用户
     * @param username 用户名
     * @return 用户信息
     */
    SysUser getUserByUsername(String username);

    /**
     * 检查用户名是否存在
     * 新增用户：excludeId传null，检查所有未删除的用户中是否已有该用户名（避免重复）；
     * 编辑用户：excludeId传当前用户的 ID，检查除了该用户外，其他未删除的用户是否有相同用户名（允许用户保留自己的用户名）。
     * @param username 用户名
     * @param excludeId 排除的用户ID（用于更新时检查）
     * @return 存在-true，不存在-false
     */
    boolean existsByUsername(String username,  Long excludeId);

    /**
     * 逻辑删除用户
     * @param userId 用户id
     * @return
     */
    boolean logicDeleteById(Long userId);

    /**
     * 分页查询用户列表
     * @param pageNum 页码
     * @param pageSize 每页条数
     * @param username 用户名（可选）
     * @param realName 真实姓名（可选）
     * @param status 状态（可选）
     */
    IPage<SysUser> pageUsers(Integer pageNum, Integer pageSize, String username, String realName, Integer status);

    /**
     * 根据ID查询用户信息（带验证）
     * @param id 用户ID
     * @return 用户信息
     */
    SysUser getUserById(Long id);

    /**
     * 更新用户状态
     * @param id 用户ID
     * @param status 新状态（0-禁用，1-启用）
     * @return 是否成功
     */
    Boolean updateUserStatus(Long id, Integer status);

    /**
     * 获取用户角色ID列表
     */
    List<Long> getUserRoleIds(Long userId);

    /**
     * 获取用户角色编码列表
     */
    List<String> getUserRoleCodes(Long userId);
}

