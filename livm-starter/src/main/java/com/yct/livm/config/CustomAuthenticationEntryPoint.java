package com.yct.livm.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.model.vo.Result;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.stereotype.Component;

import java.io.IOException;

/**
 * @Author: Gx
 * @Date: 2026/1/27
 * @Description: 自定义认证入口点
 * 
 * 作用：当用户未登录或Token无效时，统一返回401和Result格式的响应
 * 
 * 原理：
 * - Spring Security在过滤器链中检测到未认证的请求时，会调用此处理器
 * - 返回401状态码和统一的Result格式，方便前端识别和处理
 */
@Component
public class CustomAuthenticationEntryPoint implements AuthenticationEntryPoint {

    private static final Logger logger = LoggerFactory.getLogger(CustomAuthenticationEntryPoint.class);

    @Override
    public void commence(
            HttpServletRequest request,
            HttpServletResponse response,
            AuthenticationException authException) throws IOException, ServletException {
        
        logger.warn("未认证访问: {} - {}", request.getRequestURI(), authException.getMessage());
        
        // 设置响应状态码为401
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType("application/json;charset=UTF-8");
        
        // 构建统一的Result响应
        Result<?> result = Result.error(ResultCode.UNAUTHORIZED);
        
        // 将Result转换为JSON并写入响应
        ObjectMapper objectMapper = new ObjectMapper();
        response.getWriter().write(objectMapper.writeValueAsString(result));
    }
}
