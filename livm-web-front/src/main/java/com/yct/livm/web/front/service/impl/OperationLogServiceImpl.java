package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.model.pojo.OperationLog;
import com.yct.livm.web.front.mapper.OperationLogMapper;
import com.yct.livm.web.front.service.IOperationLogService;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 操作日志服务实现类
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Service
public class OperationLogServiceImpl extends ServiceImpl<OperationLogMapper, OperationLog>
        implements IOperationLogService {

    @Override
    @Async
    public void logOperation(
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
    ) {
        OperationLog log = new OperationLog();
        log.setUserId(userId);
        log.setUsername(username);
        log.setOperationType(operationType);
        log.setOperationModule(operationModule);
        log.setOperationContent(operationContent);
        log.setRequestMethod(requestMethod);
        log.setRequestUrl(requestUrl);
        log.setRequestParams(requestParams);
        log.setClientIp(clientIp);
        log.setOperationResult(operationResult);
        log.setErrorMessage(errorMessage);
        log.setDuration(duration);
        
        // 手动设置时间字段，确保不为null
        LocalDateTime now = LocalDateTime.now();
        log.setCreateTime(now);
        log.setUpdateTime(now);

        this.save(log);
    }

    @Override
    public IPage<OperationLog> pageOperationLogs(
            Page<OperationLog> page,
            Long userId,
            String module,
            Integer type,
            String startDate,
            String endDate
    ) {
        LambdaQueryWrapper<OperationLog> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(OperationLog::getDelFlag, 0)
                .orderByDesc(OperationLog::getCreateTime);

        if (userId != null) {
            wrapper.eq(OperationLog::getUserId, userId);
        }
        if (module != null && !module.isEmpty()) {
            wrapper.eq(OperationLog::getOperationModule, module);
        }
        if (type != null) {
            wrapper.eq(OperationLog::getOperationType, type);
        }
        if (startDate != null && !startDate.isEmpty()) {
            LocalDateTime start = LocalDate.parse(startDate, DateTimeFormatter.ofPattern("yyyy-MM-dd")).atStartOfDay();
            wrapper.ge(OperationLog::getCreateTime, start);
        }
        if (endDate != null && !endDate.isEmpty()) {
            LocalDateTime end = LocalDate.parse(endDate, DateTimeFormatter.ofPattern("yyyy-MM-dd")).atTime(23, 59, 59);
            wrapper.le(OperationLog::getCreateTime, end);
        }

        return this.page(page, wrapper);
    }
}
