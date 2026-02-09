package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.pojo.Notification;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.INotificationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * 通知Controller
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Tag(name = "通知管理", description = "通知相关接口")
@RestController
@RequestMapping("/front/notifications")
public class NotificationController {

    @Autowired
    private INotificationService notificationService;

    /**
     * 分页查询通知
     */
    @Operation(summary = "分页查询通知", description = "支持按类型和已读状态筛选")
    @GetMapping("/page")
    public Result<IPage<Notification>> pageNotifications(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) Integer isRead,
            @RequestParam(required = false) Integer type
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Page<Notification> page = new Page<>(pageNum, pageSize);
        IPage<Notification> result = notificationService.pageNotifications(page, userId, isRead, type);
        return Result.success(result);
    }

    /**
     * 获取未读通知数量
     */
    @Operation(summary = "获取未读通知数量", description = "获取当前用户的未读通知数量")
    @GetMapping("/unread-count")
    public Result<Long> getUnreadCount() {
        Long userId = SecurityUtils.requireCurrentUserId();
        Long count = notificationService.getUnreadCount(userId);
        return Result.success(count);
    }

    /**
     * 标记为已读
     */
    @Operation(summary = "标记为已读", description = "将指定通知标记为已读")
    @PutMapping("/{id}/read")
    public Result<Boolean> markAsRead(
            @Parameter(description = "通知ID")
            @PathVariable Long id
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = notificationService.markAsRead(id, userId);
        return Result.success(success);
    }

    /**
     * 全部标记为已读
     */
    @Operation(summary = "全部标记为已读", description = "将当前用户的所有通知标记为已读")
    @PutMapping("/read-all")
    public Result<Boolean> markAllAsRead() {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = notificationService.markAllAsRead(userId);
        return Result.success(success);
    }

    /**
     * 删除通知
     */
    @Operation(summary = "删除通知", description = "删除指定通知")
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteNotification(
            @Parameter(description = "通知ID")
            @PathVariable Long id
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        // 验证权限
        Notification notification = notificationService.lambdaQuery()
                .eq(Notification::getId, id)
                .eq(Notification::getUserId, userId)
                .one();
        if (notification == null) {
            return Result.error("通知不存在或无权限");
        }
        boolean success = notificationService.removeById(id);
        return Result.success(success);
    }

    /**
     * 手动触发检查逾期任务（用于测试）
     */
    @Operation(summary = "手动检查逾期任务", description = "手动触发检查逾期任务并创建通知（用于测试）")
    @PostMapping("/check-overdue-tasks")
    public Result<String> checkOverdueTasks() {
        notificationService.checkAndCreateOverdueTaskNotifications();
        return Result.success("检查完成，已创建逾期任务通知");
    }
}
