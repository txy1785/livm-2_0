package com.yct.livm.common.constant;

public class RedisConstant {

    private RedisConstant() {
    }

    /**
     * 缓存 Key 前缀
     */
    public static final String CACHE_PREFIX = "livm:";

    /**
     * 用户相关缓存
     */
    public static final String USER_CACHE = CACHE_PREFIX + "user:";
    public static final String USER_INFO_KEY = USER_CACHE + "info:";
    public static final String USER_SESSION_KEY = CACHE_PREFIX + "session:user:";
    public static final long USER_INFO_TTL = 3600L; // 1小时

    /**
     * 仪表盘相关缓存
     */
    public static final String DASHBOARD_CACHE = CACHE_PREFIX + "dashboard:";
    public static final String DASHBOARD_SUMMARY_KEY = DASHBOARD_CACHE + "summary:";
    public static final long DASHBOARD_TTL = 300L; // 5分钟

    /**
     * 任务相关缓存
     */
    public static final String TASK_CACHE = CACHE_PREFIX + "task:";
    public static final String TASK_LIST_KEY = TASK_CACHE + "list:";
    public static final String TASK_TODAY_KEY = TASK_CACHE + "today:";
    public static final String TASK_DETAIL_KEY = TASK_CACHE + "detail:";
    public static final long TASK_TTL = 600L; // 10分钟

    /**
     * 财务相关缓存
     */
    public static final String FINANCE_CACHE = CACHE_PREFIX + "finance:";
    public static final String FINANCE_ACCOUNTS_KEY = FINANCE_CACHE + "accounts:";
    public static final String FINANCE_BUDGET_KEY = FINANCE_CACHE + "budget:";
    public static final String FINANCE_STATISTICS_KEY = FINANCE_CACHE + "statistics:";
    public static final long FINANCE_TTL = 900L; // 15分钟

    /**
     * 健康相关缓存
     */
    public static final String HEALTH_CACHE = CACHE_PREFIX + "health:";
    public static final String HEALTH_REPORT_KEY = HEALTH_CACHE + "report:";
    public static final long HEALTH_TTL = 1800L; // 30分钟

    /**
     * 系统配置缓存
     */
    public static final String CONFIG_CACHE = CACHE_PREFIX + "config:";
    public static final long CONFIG_TTL = 86400L; // 24小时

    /**
     * 限流相关缓存
     */
    public static final String RATE_LIMIT_CACHE = CACHE_PREFIX + "rate:";
    public static final long RATE_LIMIT_TTL = 60L; // 1分钟
}
