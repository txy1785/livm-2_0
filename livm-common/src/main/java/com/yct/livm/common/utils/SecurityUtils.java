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
     * 
     * 原理：
     * - SecurityContextHolder.getContext() 获取当前线程的 SecurityContext
     * - getAuthentication() 获取认证信息（如果未登录，返回 null）
     * - getPrincipal() 获取用户身份（通常是 UserDetails 对象）
     * - UserDetails.getUsername() 获取用户名
     * 
     * @return 用户名，如果未登录返回 null
     */
    public static String getCurrentUsername() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        
        // 未登录或匿名用户
        if (authentication == null || !authentication.isAuthenticated()) {
            return null;
        }
        
        // 获取用户身份
        Object principal = authentication.getPrincipal();
        
        // principal 可能是 UserDetails、String（用户名）或其他类型
        if (principal instanceof UserDetails) {
            return ((UserDetails) principal).getUsername();
        } else if (principal instanceof String) {
            return (String) principal;
        }
        
        return null;
    }
    
    /**
     * 获取当前登录用户ID
     * 
     * 原理：
     * - 由于 UserDetails 中通常不存储用户ID，我们需要从其他地方获取
     * - 方案1：从 JWT Token 中解析（需要注入 JwtUtils）
     * - 方案2：从 Authentication.details 中获取（JWT 过滤器可以设置）
     * - 方案3：根据用户名查询数据库（性能较差，不推荐）
     * 
     * 这里使用方案2：JWT 过滤器在设置 Authentication 时，将用户ID存储到 details 中
     * 
     * @return 用户ID，如果未登录抛出异常
     * @throws BusinessException 未登录时抛出
     */
    public static Long getCurrentUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        
        // 未登录检查
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }
        
        // 方案1：从 details 中获取（JWT 过滤器设置）
        Object details = authentication.getDetails();
        if (details instanceof Long) {
            return (Long) details;
        }
        
        // 方案2：从 principal 中获取（如果 UserDetails 扩展了用户ID）
        // 这里需要自定义 UserDetails 实现类，暂时不实现
        
        // 方案3：从 Token 中解析（需要注入 JwtUtils，但静态方法无法注入）
        // 暂时抛出异常，提示需要完善
        
        throw new BusinessException(ResultCode.UNAUTHORIZED, "无法获取当前用户ID，请检查认证配置");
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
     * 原理：
     * - Authentication.getAuthorities() 返回权限列表
     * - 检查权限列表中是否包含指定权限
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
}

