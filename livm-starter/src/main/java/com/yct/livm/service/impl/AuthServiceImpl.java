package com.yct.livm.service.impl;

import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.LoginDTO;
import com.yct.livm.common.model.pojo.SysUser;
import com.yct.livm.common.model.vo.LoginVO;
import com.yct.livm.common.utils.JwtUtils;
import com.yct.livm.common.utils.PasswordUtils;
import com.yct.livm.service.IAuthService;
import com.yct.livm.web.admin.service.ISysUserService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:20
 * @Description:
 */
@Service
public class AuthServiceImpl implements IAuthService {

    @Autowired
    private ISysUserService userService;

    @Autowired
    private JwtUtils jwtUtils;

    // TODO: 需要注入角色和菜单服务（后续完善）
    // @Autowired
    // private ISysRoleService roleService;
    // @Autowired
    // private ISysMenuService menuService;

    @Override
    public LoginVO login(LoginDTO loginDTO) {
        // 1. 查询用户
        SysUser user = userService.getUserByUsername(loginDTO.getUsername());
        if (user == null) {
            throw new BusinessException(ResultCode.USERNAME_OR_PASSWORD_ERROR);
        }

        // 2. 检查用户状态
        if (user.getStatus() == 0) {
            throw new BusinessException(ResultCode.USER_DISABLED);
        }

        // 3. 验证密码
        if (!PasswordUtils.matches(loginDTO.getPassword(), user.getPassword())) {
            throw new BusinessException(ResultCode.USERNAME_OR_PASSWORD_ERROR);
        }

        // 4. 查询用户角色（TODO：后续完善）
        List<String> roleCodes = getUserRoles(user.getId());

        // 5. 生成JWT Token
        String token = jwtUtils.generateToken(user.getId(), user.getUsername(), roleCodes);

        // 6. 查询用户权限（TODO：后续完善）
        List<String> permissions = getUserPermissions(user.getId());

        // 7. 构建登录响应
        LoginVO loginVO = new LoginVO();
        BeanUtils.copyProperties(user, loginVO);
        loginVO.setToken(token);
        loginVO.setPermissions(permissions);
        loginVO.setRoles(roleCodes);

        return loginVO;
    }

    @Override
    public void logout(String token) {
        // JWT是无状态的，登出主要是客户端删除Token
        // 如果需要服务端控制，可以使用Redis存储黑名单
        // 这里暂时不做处理
    }


    /**
     * 获取用户权限列表（TODO: 后续完善）
     */
    private List<String> getUserPermissions(Long userId) {
        // TODO: 查询用户角色，再查询角色菜单关联表，获取菜单编码列表
        // 暂时返回空列表
        return new ArrayList<>();
    }

    /**
     * 获取用户角色编码列表（TODO: 后续完善）
     */
    private List<String> getUserRoles(Long userId) {
        // TODO: 查询用户角色关联表，获取角色编码列表
        // 暂时返回空列表
        return new ArrayList<>();
    }
}
