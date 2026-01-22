package com.yct.livm.common.utils;

import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;

/**
 * @Author: Gx
 * @Date: 2026/1/19 - 01 - 19 - 17:00
 * @Description: Security工具类（获取当前登录用户信息）
 *
 * 原理说明：
 * 1. Spring Security 使用 SecurityContextHolder 存储当前请求的认证信息
 * 2. SecurityContext 是线程本地变量（ThreadLocal），每个请求线程独立
 * 3. JWT 过滤器验证 Token 后，会将 Authentication 设置到 SecurityContext
 * 4. 我们可以通过 SecurityContextHolder.getContext().getAuthentication() 获取认证信息
 * 5. Authentication.getPrincipal() 返回 UserDetails 对象（包含用户名等信息）
 */
public class SecurityUtils {

    /**
     * 获取当前登录用户名
     */
    public static String getCurrentUsername() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication != null && authentication.getPrincipal() instanceof UserDetails) {
            UserDetails userDetails = (UserDetails) authentication.getPrincipal();
            return userDetails.getUsername();
        }
        return null;
    }

    /**
     * 获取当前登录用户ID
     * 注意：这个方法需要从JWT Token中获取，因为UserDetails中没有存储用户ID
     * 可以在JwtAuthenticationFilter中将用户ID存储到Authentication的details中
     */
    public static Long getCurrentUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication != null && authentication.getDetails() instanceof Long) {
            return (Long) authentication.getDetails();
        }
        return null;
    }

    /**
     * 获取当前认证信息
     *
     * @return Authentication 对象，如果未登录返回 null
     */
    public static Authentication getCurrentAuthentication() {
        return SecurityContextHolder.getContext().getAuthentication();
    }

    /**
     * 检查当前用户是否已登录
     *
     * @return true-已登录，false-未登录
     */
    public static boolean isAuthenticated() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        return authentication != null
                && authentication.isAuthenticated()
                && !"anonymousUser".equals(authentication.getPrincipal());
    }



    /**
     * 检查当前用户是否有指定权限
     *
     * @param authority 权限字符串（如 "ROLE_ADMIN" 或 "user:create"）
     * @return true-有权限，false-无权限
     */
    public static boolean hasAuthority(String authority) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated()) {
            return false;
        }

        return authentication.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals(authority));
    }

    /**
     * 获取当前登录用户ID（必须登录，否则抛异常）
     *
     * @return 用户ID
     * @throws BusinessException 如果用户未登录
     */
    public static Long requireCurrentUserId() {
        Long userId = getCurrentUserId();
        if (userId == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED, "用户未登录");
        }
        return userId;
    }
}
