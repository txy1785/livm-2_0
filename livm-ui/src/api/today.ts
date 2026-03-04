import request from '@/utils/request'

/**
 * 获取今日概览（今日待办 / 今日日程 / 已逾期待办 + 统计）
 */
export const getTodayOverview = () => {
  return request.get('/api/front/today/overview')
}

