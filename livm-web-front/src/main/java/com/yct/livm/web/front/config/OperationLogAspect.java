package com.yct.livm.web.front.config;

import com.yct.livm.common.utils.LogUtils;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IOperationLogService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Pointcut;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.util.Arrays;

/**
 * 操作日志切面
 * 自动记录Controller方法的操作日志
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Slf4j
@Aspect
@Component
public class OperationLogAspect {

    @Autowired
    private IOperationLogService operationLogService;

    /**
     * 定义切点：所有Controller的public方法
     */
    @Pointcut("execution(public * com.yct.livm.web.front.controller..*.*(..))")
    public void controllerPointcut() {
    }

    /**
     * 环绕通知：记录操作日志
     */
    @Around("controllerPointcut()")
    public Object around(ProceedingJoinPoint joinPoint) throws Throwable {
        long startTime = System.currentTimeMillis();
        HttpServletRequest request = getRequest();
        String requestMethod = request != null ? request.getMethod() : "";
        String requestUrl = request != null ? request.getRequestURI() : "";
        String clientIp = request != null ? LogUtils.getIpAddress(request) : "";

        // 获取方法信息
        String className = joinPoint.getTarget().getClass().getSimpleName();
        String methodName = joinPoint.getSignature().getName();
        Object[] args = joinPoint.getArgs();

        // 获取用户信息
        Long userId = null;
        String username = null;
        try {
            userId = SecurityUtils.getCurrentUserId();
            // username可以从UserStore获取，这里简化处理
        } catch (Exception e) {
            // 忽略异常，可能是未登录
        }

        // 解析操作类型和模块
        Integer operationType = parseOperationType(requestMethod, methodName);
        String operationModule = parseOperationModule(className);

        // 解析操作内容
        String operationContent = parseOperationContent(className, methodName, args);

        // 请求参数（简化处理，只记录前1000字符）
        String requestParams = args != null && args.length > 0
                ? Arrays.toString(args).substring(0, Math.min(1000, Arrays.toString(args).length()))
                : "";

        Integer operationResult = 1;
        String errorMessage = null;

        try {
            Object result = joinPoint.proceed();
            long duration = System.currentTimeMillis() - startTime;

            // 记录成功日志
            if (userId != null) {
                operationLogService.logOperation(
                        userId,
                        username,
                        operationType,
                        operationModule,
                        operationContent,
                        requestMethod,
                        requestUrl,
                        requestParams,
                        clientIp,
                        operationResult,
                        errorMessage,
                        duration
                );
            }

            return result;
        } catch (Throwable e) {
            long duration = System.currentTimeMillis() - startTime;
            operationResult = 0;
            errorMessage = e.getMessage();

            // 记录失败日志
            if (userId != null) {
                operationLogService.logOperation(
                        userId,
                        username,
                        operationType,
                        operationModule,
                        operationContent,
                        requestMethod,
                        requestUrl,
                        requestParams,
                        clientIp,
                        operationResult,
                        errorMessage,
                        duration
                );
            }

            throw e;
        }
    }

    private HttpServletRequest getRequest() {
        try {
            ServletRequestAttributes attributes = (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();
            return attributes != null ? attributes.getRequest() : null;
        } catch (Exception e) {
            return null;
        }
    }

    private Integer parseOperationType(String requestMethod, String methodName) {
        if (methodName.contains("login") || methodName.contains("Login")) {
            return 1; // 登录
        }
        if (methodName.contains("logout") || methodName.contains("Logout")) {
            return 2; // 登出
        }
        if (requestMethod.equals("POST") || methodName.contains("create") || methodName.contains("Create")) {
            return 3; // 新增
        }
        if (requestMethod.equals("PUT") || methodName.contains("update") || methodName.contains("Update")) {
            return 4; // 修改
        }
        if (requestMethod.equals("DELETE") || methodName.contains("delete") || methodName.contains("Delete")) {
            return 5; // 删除
        }
        return 6; // 查询
    }

    private String parseOperationModule(String className) {
        if (className.contains("Task")) {
            return "任务管理";
        }
        if (className.contains("Schedule")) {
            return "日程管理";
        }
        if (className.contains("Finance")) {
            return "财务管理";
        }
        if (className.contains("Health")) {
            return "健康追踪";
        }
        if (className.contains("Note") || className.contains("Knowledge")) {
            return "知识库";
        }
        if (className.contains("File") || className.contains("Asset")) {
            return "个人资产库";
        }
        return "系统";
    }

    private String parseOperationContent(String className, String methodName, Object[] args) {
        String module = parseOperationModule(className);
        String action = "";

        if (methodName.contains("create") || methodName.contains("Create")) {
            action = "新增";
        } else if (methodName.contains("update") || methodName.contains("Update")) {
            action = "修改";
        } else if (methodName.contains("delete") || methodName.contains("Delete")) {
            action = "删除";
        } else if (methodName.contains("list") || methodName.contains("page") || methodName.contains("get")) {
            action = "查询";
        } else {
            action = "操作";
        }

        return module + action;
    }
}
