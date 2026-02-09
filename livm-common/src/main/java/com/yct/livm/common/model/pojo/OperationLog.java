package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 操作日志实体类
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Data
@TableName("operation_log")
public class OperationLog extends BaseEntity {

    /**
     * 用户ID
     */
    @TableField("user_id")
    private Long userId;

    /**
     * 用户名
     */
    @TableField("username")
    private String username;

    /**
     * 操作类型：1-登录，2-登出，3-新增，4-修改，5-删除，6-查询
     */
    @TableField("operation_type")
    private Integer operationType;

    /**
     * 操作模块：如任务管理、财务管理等
     */
    @TableField("operation_module")
    private String operationModule;

    /**
     * 操作内容
     */
    @TableField("operation_content")
    private String operationContent;

    /**
     * 请求方法：GET、POST、PUT、DELETE等
     */
    @TableField("request_method")
    private String requestMethod;

    /**
     * 请求URL
     */
    @TableField("request_url")
    private String requestUrl;

    /**
     * 请求参数
     */
    @TableField("request_params")
    private String requestParams;

    /**
     * 客户端IP
     */
    @TableField("client_ip")
    private String clientIp;

    /**
     * 操作结果：1-成功，0-失败
     */
    @TableField("operation_result")
    private Integer operationResult;

    /**
     * 错误信息（操作失败时）
     */
    @TableField("error_message")
    private String errorMessage;

    /**
     * 操作耗时（毫秒）
     */
    @TableField("duration")
    private Long duration;
}
