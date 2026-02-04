package com.yct.livm.common.enums;

import com.yct.livm.common.model.pojo.FinanceAccount;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:50
 * @Description: 响应状态码枚举
 */
public enum ResultCode {

    // 成功
    SUCCESS(200, "操作成功"),

    // 客户端错误 4xx
    BAD_REQUEST(400, "请求参数错误"),
    UNAUTHORIZED(401, "未授权，请先登录"),
    FORBIDDEN(403, "无权限访问"),
    NOT_FOUND(404, "资源不存在"),

    // 服务器错误 5xx
    INTERNAL_SERVER_ERROR(500, "服务器内部错误"),

    // 业务错误 6xxx
    USER_NOT_FOUND(6001, "用户不存在"),
    USER_ALREADY_EXISTS(6002, "用户已存在"),
    USERNAME_OR_PASSWORD_ERROR(6003, "用户名或密码错误"),
    USER_DISABLED(6004, "用户已被禁用"),

    ROLE_NOT_FOUND(6101, "角色不存在"),
    ROLE_ALREADY_EXISTS(6102, "角色编码已存在"),
    ROLE_IN_USE(6103, "角色正在使用中，无法删除"),

    MENU_NOT_FOUND(6201, "菜单不存在"),
    MENU_HAS_CHILDREN(6202, "菜单存在子菜单，无法删除"),

    TASK_NOT_FOUND(6301, "任务不存在"),
    TASK_STATUS_ERROR(6302, "任务状态错误"),

    SCHEDULE_NOT_FOUND(6401, "日程不存在"),

    FOLDER_NOT_FOUND(6501, "文件夹不存在"),
    FOLDER_FORBIDDEN(6503, "无权访问该文件夹"),
    FOLDER_IN_FOLDER_USE(6502, "该文件夹下存在子文件夹，无法删除"),
    FOLDER_IN_NOTE_USE(6502, "该文件夹下存在文件，无法删除"),

    NOTE_NOT_FOUND(6601, "笔记不存在"),

    FINANCE_ACCOUNT_NOT_FOUND(6701, "账户不存在"),
    FINANCE_CATEGORY_NOT_FOUND(6701, "账户分类不存在"),
    FINANCE_RECORD_NOT_FOUND(6701, "财务记录不存在"),
    FINANCE_BUDGET_NOT_FOUND(6701, "预算对象不存在"),
    FINANCE_BUDGET_BAD_REQUEST(6700, "参数错误"),

    FINANCE_ACCOUNT_FORBIDDEN(6703, "无权访问该账户"),
    FINANCE_CATEGORY_FORBIDDEN(6703, "无权访问该分类"),
    FINANCE_RECORD_FORBIDDEN(6703, "无权访问该财务记录"),
    FINANCE_BUDGET_FORBIDDEN(6703, "无权访问该预算对象"),

    HEALTH_SLEEP_NOT_FOUND(6804, "睡眠记录不存在"),
    HEALTH_SLEEP_FORBIDDEN(6803, "无权访问该睡眠记录"),
    HEALTH_SLEEP_BAD_REQUEST(6800, "睡眠时长不在合理范围内"),
    HEALTH_EXERCISE_NOT_FOUND(6804, "运动记录不存在"),
    HEALTH_EXERCISE_FORBIDDEN(6803, "无权访问该运动记录"),
    HEALTH_EXERCISE_BAD_REQUEST(6800, "参数错误")
    ;

    private final Integer code;
    private final String message;

    ResultCode(Integer code, String message) {
        this.code = code;
        this.message = message;
    }

    public Integer getCode() {
        return code;
    }

    public String getMessage() {
        return message;
    }
}
