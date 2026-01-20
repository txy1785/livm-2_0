package com.yct.livm.web.admin.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.UserDTO;
import com.yct.livm.common.model.pojo.SysUser;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.PasswordUtils;
import com.yct.livm.common.utils.StringUtils;
import com.yct.livm.web.admin.mapper.SysUserMapper;
import com.yct.livm.web.admin.mapper.SysUserRoleMapper;
import com.yct.livm.web.admin.service.ISysUserService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

import static com.yct.livm.common.constant.UserConstant.DEFAULT_USER_PASSWORD;
import static com.yct.livm.common.constant.UserConstant.DEFAULT_USER_STATUS;
import static com.yct.livm.common.enums.ResultCode.USER_ALREADY_EXISTS;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:01
 * @Description:
 */
@Service
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements ISysUserService {

    @Autowired
    private SysUserRoleMapper userRoleMapper;

    @Override
    public Long createUser(UserDTO userDTO) {
        // 1. 检查用户名是否已经存在
        if (existsByUsername(userDTO.getUsername(), null)) {
            throw new BusinessException(USER_ALREADY_EXISTS);
        }
        // 2. 创建用户对象
        SysUser user = new SysUser();
        BeanUtils.copyProperties(userDTO, user);

        // 3. 加密密码
        if (StringUtils.hasText(userDTO.getPassword())) {
            user.setPassword(PasswordUtils.encode(userDTO.getPassword()));
        } else {
            // 3.1 默认密码
            user.setPassword(PasswordUtils.encode(DEFAULT_USER_PASSWORD));
        }

        // 4. 设置默认状态
        if (user.getStatus() == null) {
            user.setStatus(DEFAULT_USER_STATUS);
        }

        // 5. 保存用户
        this.save(user);

        // 6. 返回保存的用户id
        return user.getId();
    }

    @Override
    public boolean updateUser(UserDTO userDTO) {
        // 1. 检查用户是否存在
        SysUser existUser = this.getById(userDTO.getId());
        if (existUser == null) {
            throw new BusinessException(ResultCode.USER_NOT_FOUND);
        }

        // 2. 检查用户名是否已被其他用户使用
        if (this.existsByUsername(userDTO.getUsername(), userDTO.getId())) {
            throw new BusinessException(USER_ALREADY_EXISTS);
        }

        // 3. 复制属性
        SysUser user = new SysUser();
        BeanUtils.copyProperties(userDTO, user);

        // 4. 如果密码不为空，则加密更新
        if (StringUtils.hasText(userDTO.getPassword())) {
            user.setPassword(PasswordUtils.encode(userDTO.getPassword()));
        } else {
            // 4.1 密码为空时不更新密码
            user.setPassword(null);
        }
        // 5. 更新用户并返回
        return updateById(user);
    }

    @Override
    public SysUser getUserByUsername(String username) {
        // todo 后续看一看有没有做参数检验
        return lambdaQuery()
                .eq(SysUser::getUsername, username)
                .eq(SysUser::getDelFlag, 0)
                .one();
    }

    @Override
    public boolean existsByUsername(String username, Long excludeId) {

        return lambdaQuery().eq(SysUser::getUsername, username)
                .eq(SysUser::getDelFlag, 0)
                .ne(excludeId != null, SysUser::getId, excludeId)
                .count() > 0;
    }

    @Override
    public boolean logicDeleteById(Long userId) {

        //1. 检查用户是否存在且没有被删除
        SysUser existUser = this.getById(userId);
        if (existUser == null || existUser.getDelFlag() == 1) {
            throw new BusinessException(ResultCode.USER_NOT_FOUND);
        }

        //2. 使用 LambdaUpdateWrapper 更新 delFlag 字段
        // //   这种方式可以绕过 @TableLogic 注解的限制，直接更新逻辑删除字段
        // LambdaUpdateWrapper<SysUser> updateWrapper = new LambdaUpdateWrapper<>();
        // updateWrapper.eq(SysUser::getId, userId)
        //         .set(SysUser::getDelFlag, 1);
        // // updateTime 字段会自动填充（通过 MyMetaObjectHandler）
        //
        // //3. 执行更新
        // return this.update(updateWrapper);
        return this.removeById(userId);

    }

    @Override
    public IPage<SysUser> pageUsers(Integer pageNum, Integer pageSize, String username, String realName, Integer status) {

        Page<SysUser> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<SysUser> wrapper = new LambdaQueryWrapper<>();

        // 条件查询
        if (username != null && !username.isEmpty()) {
            wrapper.like(SysUser::getUsername, username);
        }
        if (realName != null && !realName.isEmpty()) {
            wrapper.like(SysUser::getRealName, realName);
        }
        if (status != null) {
            wrapper.eq(SysUser::getStatus, status);
        }

        // 只查询未删除的记录
        wrapper.eq(SysUser::getDelFlag, 0);
        // 按创建时间倒序
        wrapper.orderByDesc(SysUser::getCreateTime);
        return page(page, wrapper);
    }

    @Override
    public SysUser getUserById(Long id) {
        SysUser user = this.getById(id);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_FOUND);
        }
        return user;
    }

    @Override
    public Boolean updateUserStatus(Long id, Integer status) {
        // 1. 验证用户是否存在且未删除
        this.getUserById(id); // 复用上面的方法，因为这个方法已经包含了验证

        // 2. 更新状态
        SysUser updateUser = new SysUser();
        updateUser.setId(id);
        updateUser.setStatus(status);

        // 3. 执行更新
        return updateById(updateUser);
    }

    @Override
    public List<Long> getUserRoleIds(Long userId) {
        this.getUserById(userId);
        return userRoleMapper.selectRoleIdListByUserId(userId);
    }

    @Override
    public List<String> getUserRoleCodes(Long userId) {
        List<Long> userRoleIds = this.getUserRoleIds(userId);
        return userRoleMapper.selectRoleCodeListById(userRoleIds);
    }
}