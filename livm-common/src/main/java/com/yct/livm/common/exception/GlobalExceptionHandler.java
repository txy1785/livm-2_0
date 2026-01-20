package com.yct.livm.common.exception;

import com.yct.livm.common.constant.ExceptionMessage;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.model.vo.Result;
// TODO: 添加 JWT 依赖后取消注释
// import io.jsonwebtoken.ExpiredJwtException;
// import io.jsonwebtoken.JwtException;
import jakarta.validation.ConstraintViolation;
import jakarta.validation.ConstraintViolationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.AccountExpiredException;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.DisabledException;
import org.springframework.security.authentication.LockedException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.validation.BindException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.Set;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:51
 * @Description: 全局异常处理器
 * 
 * 设计原理：
 * 1. @RestControllerAdvice：作用于所有 @RestController，统一处理异常
 * 2. @ExceptionHandler：指定处理的异常类型
 * 3. @ResponseStatus：设置 HTTP 状态码（可选，也可以返回 200，用 Result.code 表示错误）
 * 
 * 异常处理优先级：
 * 1. 具体异常（如 BusinessException）优先于通用异常（Exception）
 * 2. Spring Security 异常会被 Security 过滤器先处理，但我们可以在这里再次处理
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger logger = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    /**
     * 处理业务异常
     * 
     * 原理：
     * - BusinessException 是我们自定义的业务异常
     * - 包含 code 和 message，直接转换为 Result
     * - 返回 HTTP 200，用 Result.code 表示错误类型
     */
    @ExceptionHandler(BusinessException.class)
    @ResponseStatus(HttpStatus.OK)
    public Result<?> handleBusinessException(BusinessException e) {
        logger.warn("业务异常: {}", e.getMessage());
        return Result.error(e.getCode(), e.getMessage());
    }

    /**
     * 处理参数验证异常（@RequestBody + @Valid）
     * 
     * 原理：
     * - @Valid 验证失败时，Spring 抛出 MethodArgumentNotValidException
     * - 从 BindingResult 中获取所有字段错误
     * - 拼接错误消息返回给前端
     */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Result<?> handleMethodArgumentNotValidException(MethodArgumentNotValidException e) {
        String message = e.getBindingResult().getFieldErrors().stream()
                .map(FieldError::getDefaultMessage)
                .collect(Collectors.joining(", "));
        logger.warn("参数验证失败: {}", message);
        return Result.error(ResultCode.BAD_REQUEST.getCode(), message);
    }

    /**
     * 处理参数绑定异常（@ModelAttribute + @Valid）
     */
    @ExceptionHandler(BindException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Result<?> handleBindException(BindException e) {
        String message = e.getBindingResult().getFieldErrors().stream()
                .map(FieldError::getDefaultMessage)
                .collect(Collectors.joining(", "));
        logger.warn("参数绑定失败: {}", message);
        return Result.error(ResultCode.BAD_REQUEST.getCode(), message);
    }

    /**
     * 处理约束违反异常（@PathVariable、@RequestParam 等）
     * 
     * 原理：
     * - 使用 @Validated 验证方法参数时，验证失败抛出此异常
     * - 从 ConstraintViolation 中获取错误消息
     */
    @ExceptionHandler(ConstraintViolationException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Result<?> handleConstraintViolationException(ConstraintViolationException e) {
        Set<ConstraintViolation<?>> violations = e.getConstraintViolations();
        String message = violations.stream()
                .map(ConstraintViolation::getMessage)
                .collect(Collectors.joining(", "));
        logger.warn("约束违反: {}", message);
        return Result.error(ResultCode.BAD_REQUEST.getCode(), message);
    }

    // ========== Spring Security 异常处理 ==========

    /**
     * 处理认证异常（未登录、Token 无效等）
     * 
     * 原理：
     * - Spring Security 验证失败时抛出 AuthenticationException
     * - 这是一个父类，包含多种子异常（BadCredentialsException、DisabledException 等）
     * - 我们需要根据具体异常类型返回不同的错误消息
     * 
     * 为什么返回 401？
     * - HTTP 401 Unauthorized：表示"未认证"（需要登录）
     * - HTTP 403 Forbidden：表示"已认证但无权限"
     */
    @ExceptionHandler(AuthenticationException.class)
    @ResponseStatus(HttpStatus.UNAUTHORIZED)
    public Result<?> handleAuthenticationException(AuthenticationException e) {
        logger.warn("认证失败: {}", e.getMessage());
        
        // 根据异常类型返回不同的错误消息
        if (e instanceof BadCredentialsException) {
            return Result.error(ResultCode.USERNAME_OR_PASSWORD_ERROR);
        } else if (e instanceof DisabledException) {
            return Result.error(ResultCode.USER_DISABLED);
        } else if (e instanceof AccountExpiredException) {
            return Result.error(ResultCode.UNAUTHORIZED.getCode(), ExceptionMessage.ACCOUNT_EXPIRED);
        } else if (e instanceof LockedException) {
            return Result.error(ResultCode.UNAUTHORIZED.getCode(), ExceptionMessage.ACCOUNT_LOCKED);
        }
        
        // 其他认证异常
        return Result.error(ResultCode.UNAUTHORIZED);
    }

    /**
     * 处理授权异常（已登录但无权限）
     * 
     * 原理：
     * - 用户已登录，但尝试访问没有权限的资源时抛出
     * - 返回 403 Forbidden
     */
    @ExceptionHandler(AccessDeniedException.class)
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public Result<?> handleAccessDeniedException(AccessDeniedException e) {
        logger.warn("无权限访问: {}", e.getMessage());
        return Result.error(ResultCode.FORBIDDEN);
    }

    /**
     * 处理 JWT 相关异常
     * 
     * 原理：
     * - JWT Token 解析失败、过期等异常
     * - 这些异常通常在 JWT 过滤器中抛出
     * - 我们需要捕获并返回友好的错误信息
     * 
     * TODO: 添加 JWT 依赖后取消注释
     */
    /*
    @ExceptionHandler(JwtException.class)
    @ResponseStatus(HttpStatus.UNAUTHORIZED)
    public Result<?> handleJwtException(JwtException e) {
        logger.warn("JWT 异常: {}", e.getMessage());
        
        if (e instanceof ExpiredJwtException) {
            return Result.error(ResultCode.UNAUTHORIZED.getCode(), ExceptionMessage.TOKEN_EXPIRED);
        }
        
        return Result.error(ResultCode.UNAUTHORIZED.getCode(), ExceptionMessage.TOKEN_INVALID);
    }
    */

    /**
     * 处理其他所有异常
     * 
     * 原理：
     * - 这是"兜底"异常处理器
     * - 捕获所有未被上面处理器处理的异常
     * - 记录详细日志，但返回通用错误信息（避免暴露系统内部错误）
     */
    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public Result<?> handleException(Exception e) {
        // 记录详细异常信息到日志（包含堆栈）
        logger.error("系统异常", e);
        
        // 返回通用错误信息（不暴露系统内部错误）
        return Result.error(ResultCode.INTERNAL_SERVER_ERROR);
    }
}
