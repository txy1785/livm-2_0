package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.model.pojo.Notification;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.web.front.mapper.NotificationMapper;
import com.yct.livm.web.front.mapper.TaskMapper;
import com.yct.livm.web.front.service.INotificationService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 通知服务实现类
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Slf4j
@Service
public class NotificationServiceImpl extends ServiceImpl<NotificationMapper, Notification>
        implements INotificationService {

    @Autowired
    private TaskMapper taskMapper;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Long createNotification(Long userId, Integer notificationType, String title, String content, Long bizId) {
        Notification notification = new Notification();
        notification.setUserId(userId);
        notification.setNotificationType(notificationType);
        notification.setTitle(title);
        notification.setContent(content);
        notification.setBizId(bizId);
        notification.setIsRead(0);

        this.save(notification);
        return notification.getId();
    }

    @Override
    public IPage<Notification> pageNotifications(Page<Notification> page, Long userId, Integer isRead, Integer type) {
        LambdaQueryWrapper<Notification> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Notification::getUserId, userId)
                .eq(Notification::getDelFlag, 0)
                .orderByDesc(Notification::getCreateTime);

        if (isRead != null) {
            wrapper.eq(Notification::getIsRead, isRead);
        }
        if (type != null) {
            wrapper.eq(Notification::getNotificationType, type);
        }

        return this.page(page, wrapper);
    }

    @Override
    public Long getUnreadCount(Long userId) {
        LambdaQueryWrapper<Notification> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Notification::getUserId, userId)
                .eq(Notification::getDelFlag, 0)
                .eq(Notification::getIsRead, 0);

        return this.count(wrapper);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean markAsRead(Long notificationId, Long userId) {
        Notification notification = this.lambdaQuery()
                .eq(Notification::getId, notificationId)
                .eq(Notification::getUserId, userId)
                .eq(Notification::getDelFlag, 0)
                .one();

        if (notification == null) {
            return false;
        }

        notification.setIsRead(1);
        notification.setReadTime(LocalDateTime.now());
        return this.updateById(notification);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean markAllAsRead(Long userId) {
        List<Notification> notifications = this.lambdaQuery()
                .eq(Notification::getUserId, userId)
                .eq(Notification::getDelFlag, 0)
                .eq(Notification::getIsRead, 0)
                .list();

        if (notifications.isEmpty()) {
            return true;
        }

        LocalDateTime now = LocalDateTime.now();
        notifications.forEach(n -> {
            n.setIsRead(1);
            n.setReadTime(now);
        });

        return this.updateBatchById(notifications);
    }

    /**
     * 每日定时检查逾期任务并创建提醒
     * 每天凌晨1点执行
     */
    @Scheduled(cron = "0 0 1 * * ?")
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void checkAndCreateOverdueTaskNotifications() {
        log.info("开始检查逾期任务...");

        LocalDateTime now = LocalDateTime.now();

        // 查询所有未完成且已逾期的任务
        com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<Task> taskWrapper =
                new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<>();
        taskWrapper.eq(Task::getDelFlag, 0)
                .ne(Task::getStatus, 2) // 未完成
                .lt(Task::getDeadline, now); // 已逾期：截止时间早于当前时间

        List<Task> overdueTasks = taskMapper.selectList(taskWrapper);

        int count = 0;
        for (Task task : overdueTasks) {
            // 检查今天是否已经发送过提醒
            boolean alreadyNotified = this.lambdaQuery()
                    .eq(Notification::getUserId, task.getUserId())
                    .eq(Notification::getNotificationType, 1) // 任务提醒
                    .eq(Notification::getBizId, task.getId())
                    .ge(Notification::getCreateTime, now.toLocalDate().atStartOfDay())
                    .count() > 0;

            if (!alreadyNotified) {
                String title = "任务逾期提醒";
                String content = String.format("任务「%s」已逾期，截止时间：%s",
                        task.getTaskName(),
                        task.getDeadline() != null ? task.getDeadline().toString() : "未设置");

                createNotification(
                        task.getUserId(),
                        1, // 任务提醒
                        title,
                        content,
                        task.getId()
                );
                count++;
            }
        }

        log.info("检查完成，共创建 {} 条逾期任务提醒", count);
    }
}
