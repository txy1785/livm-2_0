package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.Notification;

import java.util.List;

/**
 * 通知服务接口
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
public interface INotificationService extends IService<Notification> {

    /**
     * 创建通知
     *
     * @param userId           用户ID
     * @param notificationType 通知类型
     * @param title            标题
     * @param content          内容
     * @param bizId            关联业务ID
     * @return 通知ID
     */
    Long createNotification(Long userId, Integer notificationType, String title, String content, Long bizId);

    /**
     * 分页查询通知
     *
     * @param page     分页对象
     * @param userId   用户ID
     * @param isRead   是否已读（可选）
     * @param type     通知类型（可选）
     * @return 分页结果
     */
    IPage<Notification> pageNotifications(Page<Notification> page, Long userId, Integer isRead, Integer type);

    /**
     * 获取未读通知数量
     *
     * @param userId 用户ID
     * @return 未读数量
     */
    Long getUnreadCount(Long userId);

    /**
     * 标记为已读
     *
     * @param notificationId 通知ID
     * @param userId         用户ID
     * @return 是否成功
     */
    boolean markAsRead(Long notificationId, Long userId);

    /**
     * 全部标记为已读
     *
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean markAllAsRead(Long userId);

    /**
     * 检查并创建逾期任务提醒
     */
    void checkAndCreateOverdueTaskNotifications();
}
