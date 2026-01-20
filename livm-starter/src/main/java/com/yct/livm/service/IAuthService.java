package com.yct.livm.service;

import com.yct.livm.common.model.dto.LoginDTO;
import com.yct.livm.common.model.vo.LoginVO;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:19
 * @Description: 认证服务接口
 */
public interface IAuthService {

    /**
     * 用户登录
     * @param loginDTO 登录信息
     * @return 登录响应（包含Token和用户信息）
     */
    LoginVO login(LoginDTO loginDTO);

    /**
     * 用户登出
     * @param token Token
     */
    void logout(String token);
}
