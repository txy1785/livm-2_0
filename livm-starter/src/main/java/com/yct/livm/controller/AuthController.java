package com.yct.livm.controller;

import com.yct.livm.common.model.dto.LoginDTO;
import com.yct.livm.common.model.vo.LoginVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.model.vo.SessionVO;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.service.IAuthService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:34
 * @Description: 认证控制器
 */
@RestController
@RequestMapping("/auth")
public class AuthController {

    @Autowired
    private IAuthService authService;

    /**
     * 用户登录
     */
    @PostMapping("/login")
    public Result<LoginVO> login(@Valid @RequestBody LoginDTO loginDTO) {
        LoginVO loginVO = authService.login(loginDTO);
        return Result.success(loginVO);
    }

    /**
     * 用户登出
     */
    @PostMapping("/logout")
    public Result<Void> logout(@RequestHeader(value = "Authorization", required = false) String authorization) {
        // 1. 提取纯Token字符串（剥离Bearer前缀）
        String token = authorization != null && authorization.startsWith("Bearer ")
                ? authorization.substring(7)
                : null;
        authService.logout(token);
        return Result.success();
    }

    /**
     * 获取当前用户会话列表
     */
    @GetMapping("/sessions")
    public Result<List<SessionVO>> getSessions(@RequestHeader(value = "Authorization", required = false) String authorization) {
        Long userId = SecurityUtils.requireCurrentUserId();
        String token = authorization != null && authorization.startsWith("Bearer ")
                ? authorization.substring(7)
                : null;
        return Result.success(authService.getSessions(userId, token));
    }

    /**
     * 踢出指定会话
     */
    @DeleteMapping("/sessions/{sessionId}")
    public Result<Void> kickoutSession(@PathVariable String sessionId) {
        Long userId = SecurityUtils.requireCurrentUserId();
        authService.kickoutSession(userId, sessionId);
        return Result.success();
    }
}
