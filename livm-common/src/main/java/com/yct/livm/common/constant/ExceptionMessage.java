package com.yct.livm.common.constant;

/**
 * @Author: Gx
 * @Date: 2026/1/19 - 01 - 19 - 15:49
 * @Description: 异常消息常量类
 * 
 * 设计原则：
 * 1. 只存储会在多个地方复用的消息
 * 2. 业务规则相关的消息（如时间校验）
 * 3. 权限相关的统一消息
 * 4. DTO 验证消息不需要放在这里（直接写在注解上更清晰）
 */
public class ExceptionMessage {

    // ========== 任务模块 ==========
    /** 开始时间不能晚于结束时间 */
    public static final String START_TIME_NOT_IS_AFTER_END_TIME = "开始时间不能晚于结束时间";

    // ========== 日程模块 ==========
    /** 无权访问该日程 */
    public static final String FORBIDDEN_GET_SCHEDULE = "无权访问该日程";
    
    /** 无权访问该任务 */
    public static final String FORBIDDEN_GET_TASK = "无权访问该任务";

    // ========== 认证授权模块 ==========
    /** Token 已过期 */
    public static final String TOKEN_EXPIRED = "Token 已过期，请重新登录";
    
    /** Token 无效 */
    public static final String TOKEN_INVALID = "Token 无效，请重新登录";
    
    /** 未登录或 Token 已失效 */
    public static final String UNAUTHORIZED = "未登录或 Token 已失效，请先登录";
    
    /** 无权限访问该资源 */
    public static final String FORBIDDEN = "无权限访问该资源";
    
    /** 用户名或密码错误 */
    public static final String BAD_CREDENTIALS = "用户名或密码错误";
    
    /** 账户已被禁用 */
    public static final String ACCOUNT_DISABLED = "账户已被禁用，请联系管理员";
    
    /** 账户已被锁定 */
    public static final String ACCOUNT_LOCKED = "账户已被锁定，请联系管理员";
    
    /** 账户已过期 */
    public static final String ACCOUNT_EXPIRED = "账户已过期，请联系管理员";
}
