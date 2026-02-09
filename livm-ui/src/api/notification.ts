import request from '@/utils/request'

/**
 * 通知接口
 */
export interface Notification {
  id: number
  userId: number
  notificationType: number // 1-任务提醒，2-日程提醒，3-系统消息
  title: string
  content: string
  bizId?: number
  isRead: number // 0-未读，1-已读
  readTime?: string
  createTime: string
  updateTime: string
}

/**
 * 分页查询通知
 */
export const pageNotifications = (
  pageNum: number,
  pageSize: number,
  isRead?: number,
  type?: number,
) => {
  return request.get('/api/front/notifications/page', {
    params: { pageNum, pageSize, isRead, type },
  })
}

/**
 * 获取未读通知数量
 */
export const getUnreadCount = () => {
  return request.get('/api/front/notifications/unread-count')
}

/**
 * 标记为已读
 */
export const markAsRead = (id: number) => {
  return request.put(`/api/front/notifications/${id}/read`)
}

/**
 * 全部标记为已读
 */
export const markAllAsRead = () => {
  return request.put('/api/front/notifications/read-all')
}

/**
 * 删除通知
 */
export const deleteNotification = (id: number) => {
  return request.delete(`/api/front/notifications/${id}`)
}

/**
 * 手动检查逾期任务（用于测试）
 */
export const checkOverdueTasks = () => {
  return request.post('/api/front/notifications/check-overdue-tasks')
}
