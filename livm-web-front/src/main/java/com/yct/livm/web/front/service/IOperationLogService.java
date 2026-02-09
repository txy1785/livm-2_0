package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.OperationLog;

/**
 * 操作日志服务接口
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
public interface IOperationLogService extends IService<OperationLog> {

    /**
     * 记录操作日志
     *
     * @param userId          用户ID
     * @param username        用户名
     * @param operationType   操作类型
     * @param operationModule 操作模块
     * @param operationContent 操作内容
     * @param requestMethod   请求方法
     * @param requestUrl      请求URL
     * @param requestParams   请求参数
     * @param clientIp        客户端IP
     * @param operationResult 操作结果
     * @param errorMessage    错误信息
     * @param duration        操作耗时
     */
    void logOperation(
            Long userId,
            String username,
            Integer operationType,
            String operationModule,
            String operationContent,
            String requestMethod,
            String requestUrl,
            String requestParams,
            String clientIp,
            Integer operationResult,
            String errorMessage,
            Long duration
    );

    /**
     * 分页查询操作日志
     *
     * @param page     分页对象
     * @param userId   用户ID（可选，管理员可查看所有）
     * @param module   操作模块（可选）
     * @param type     操作类型（可选）
     * @param startDate 开始日期（可选）
     * @param endDate   结束日期（可选）
     * @return 分页结果
     */
    IPage<OperationLog> pageOperationLogs(
            Page<OperationLog> page,
            Long userId,
            String module,
            Integer type,
            String startDate,
            String endDate
    );
}
