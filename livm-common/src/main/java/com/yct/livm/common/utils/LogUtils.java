package com.yct.livm.common.utils;

import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;

import java.net.InetAddress;
import java.net.UnknownHostException;

/**
 * 日志工具类
 * 用于记录操作日志，包含操作人、操作内容、IP等信息
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
public class LogUtils {

    private static final Logger OPERATION_LOGGER = LoggerFactory.getLogger("OPERATION");

    /**
     * 记录操作日志
     *
     * @param userId    用户ID
     * @param username  用户名
     * @param operation 操作内容
     * @param request   HTTP请求（用于获取IP）
     */
    public static void logOperation(Long userId, String username, String operation, HttpServletRequest request) {
        try {
            // 使用MDC存储上下文信息
            MDC.put("userId", String.valueOf(userId));
            MDC.put("username", username);
            MDC.put("ip", getIpAddress(request));
            MDC.put("operation", operation);

            OPERATION_LOGGER.info("操作日志: userId={}, username={}, ip={}, operation={}",
                    userId, username, getIpAddress(request), operation);

        } finally {
            // 清除MDC，避免内存泄漏
            MDC.clear();
        }
    }

    /**
     * 记录操作日志（简化版）
     *
     * @param userId    用户ID
     * @param operation 操作内容
     */
    public static void logOperation(Long userId, String operation) {
        logOperation(userId, null, operation, null);
    }

    /**
     * 获取客户端IP地址
     *
     * @param request HTTP请求
     * @return IP地址
     */
    public static String getIpAddress(HttpServletRequest request) {
        if (request == null) {
            return "unknown";
        }

        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("WL-Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("HTTP_CLIENT_IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("HTTP_X_FORWARDED_FOR");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }

        // 如果是多级代理，取第一个IP
        if (ip != null && ip.contains(",")) {
            ip = ip.split(",")[0].trim();
        }

        // 如果是本地IP，尝试获取本机IP
        if ("127.0.0.1".equals(ip) || "0:0:0:0:0:0:0:1".equals(ip)) {
            try {
                ip = InetAddress.getLocalHost().getHostAddress();
            } catch (UnknownHostException e) {
                // 忽略异常
            }
        }

        return ip == null ? "unknown" : ip;
    }

    /**
     * 记录错误日志
     *
     * @param logger    日志记录器
     * @param message   错误消息
     * @param throwable 异常对象
     */
    public static void logError(Logger logger, String message, Throwable throwable) {
        logger.error(message, throwable);
    }

    /**
     * 记录错误日志（带用户信息）
     *
     * @param logger    日志记录器
     * @param userId    用户ID
     * @param message   错误消息
     * @param throwable 异常对象
     */
    public static void logError(Logger logger, Long userId, String message, Throwable throwable) {
        try {
            MDC.put("userId", String.valueOf(userId));
            logger.error("用户ID: {}, 错误: {}", userId, message, throwable);
        } finally {
            MDC.clear();
        }
    }
}
