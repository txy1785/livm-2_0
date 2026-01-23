import request from '@/utils/request'

/**
 * 根据日期获取今日日程列表
 * @param scheduleDate 格式为 YYYY-MM-DD
 */
export const getSchedulesByDate = (scheduleDate: string) => {
  return request.get('/api/front/schedule/date', {
    params: { scheduleDate },
  })
}

