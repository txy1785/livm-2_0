package com.yct.livm.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.model.vo.Result;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.web.access.AccessDeniedHandler;
import org.springframework.stereotype.Component;

import java.io.IOException;

/**
 * @Author: Gx
 * @Date: 2026/1/27
 * @Description: 自定义访问拒绝处理器
 * 
 * 作用：当用户已登录但无权限访问资源时，统一返回403和Result格式的响应
 * 
 * 原理：
 * - Spring Security在检测到已认证但无权限的请求时，会调用此处理器
 * - 返回403状态码和统一的Result格式，方便前端识别和处理
 */
@Component
public class CustomAccessDeniedHandler implements AccessDeniedHandler {

    private static final Logger logger = LoggerFactory.getLogger(CustomAccessDeniedHandler.class);

    @Override
    public void handle(
            HttpServletRequest request,
            HttpServletResponse response,
            AccessDeniedException accessDeniedException) throws IOException, ServletException {
        
        logger.warn("无权限访问: {} - {}", request.getRequestURI(), accessDeniedException.getMessage());
        
        // 设置响应状态码为403
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        response.setContentType("application/json;charset=UTF-8");
        
        // 构建统一的Result响应
        Result<?> result = Result.error(ResultCode.FORBIDDEN);
        
        // 将Result转换为JSON并写入响应
        ObjectMapper objectMapper = new ObjectMapper();
        response.getWriter().write(objectMapper.writeValueAsString(result));
    }
}
