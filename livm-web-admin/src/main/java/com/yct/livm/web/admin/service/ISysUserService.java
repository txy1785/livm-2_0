package com.yct.livm.web.admin.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.UserDTO;
import com.yct.livm.common.model.pojo.SysUser;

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
}

