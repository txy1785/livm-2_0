package com.yct.livm.service;

import com.yct.livm.common.model.dto.LoginDTO;
import com.yct.livm.common.model.vo.LoginVO;
import com.yct.livm.common.model.vo.SessionVO;

import java.util.List;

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

    /**
     * 获取当前用户会话列表
     */
    List<SessionVO> getSessions(Long userId, String currentToken);

    /**
     * 踢出指定会话
     */
    void kickoutSession(Long userId, String sessionId);
}
