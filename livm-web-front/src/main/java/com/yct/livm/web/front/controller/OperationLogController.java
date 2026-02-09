package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.pojo.OperationLog;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IOperationLogService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * 操作日志Controller
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Tag(name = "操作日志", description = "操作日志相关接口")
@RestController
@RequestMapping("/front/operation-logs")
public class OperationLogController {

    @Autowired
    private IOperationLogService operationLogService;

    /**
     * 分页查询操作日志
     */
    @Operation(summary = "分页查询操作日志", description = "支持按用户、模块、类型、日期范围筛选")
    @GetMapping("/page")
    public Result<IPage<OperationLog>> pageOperationLogs(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) Long userId,
            @RequestParam(required = false) String module,
            @RequestParam(required = false) Integer type,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate
    ) {
        // 普通用户只能查看自己的日志
        Long currentUserId = SecurityUtils.requireCurrentUserId();
        if (userId == null) {
            userId = currentUserId;
        } else if (!userId.equals(currentUserId)) {
            // 如果不是查看自己的日志，需要管理员权限（这里简化处理，直接返回错误）
            return Result.error("无权限查看其他用户的操作日志");
        }

        Page<OperationLog> page = new Page<>(pageNum, pageSize);
        IPage<OperationLog> result = operationLogService.pageOperationLogs(
                page, userId, module, type, startDate, endDate
        );
        return Result.success(result);
    }
}
