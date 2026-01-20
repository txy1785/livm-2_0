package com.yct.livm.controller;

import com.yct.livm.common.model.dto.LoginDTO;
import com.yct.livm.common.model.vo.LoginVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.service.IAuthService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:34
 * @Description: 认证控制器
 */
@RestController
@RequestMapping("/api/auth")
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
    public Result<Void> logout(@RequestHeader("Authorization") String authorization) {
        // 1. 提取纯Token字符串（剥离Bearer前缀）
        String token = authorization != null && authorization.startsWith("Bearer ")
                ? authorization.substring(7)
                : null;
        authService.logout(token);
        return Result.success();
    }
}
