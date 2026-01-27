package com.yct.livm.service.impl;

import com.yct.livm.common.model.pojo.SysUser;
import com.yct.livm.web.admin.service.ISysUserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.ArrayList;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 16:57
 * @Description:
 */
@Service
public class UserDetailsServiceImpl implements UserDetailsService {

    @Autowired
    private ISysUserService userService;

    /**
     * 根据用户名加载用户
     * @param username
     * @return
     * @throws UsernameNotFoundException
     */
    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {

        // 1.查询用户
        SysUser user = userService.getUserByUsername(username);
        if (user == null) {
            throw new UsernameNotFoundException("用户不存在" + username);
        }

        // 2.检查用户状态
        if (user.getStatus() == 0) {
            throw new UsernameNotFoundException("用户已被禁用" + username);
        }

        // 3.构建UserDetails对象
        // 注意：这里暂时不设置权限，权限验证在 JWT Filter中处理
        return User.builder()
                .username(user.getUsername())
                .password(user.getPassword())
                .disabled(user.getStatus() == 0)
                .authorities(new ArrayList<>()) // 权限列表，暂时为空
                .build();
        /**
         * disabled(true)：标记该用户已被禁用，Spring Security 会自动拒绝这个用户的认证请求（登录时直接失败）；
         * disabled(false)：标记该用户可用，允许正常认证。
         */
    }
}
