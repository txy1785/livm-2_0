import request from '@/utils/request'

/**
 * 根据日期获取日程列表
 * @param scheduleDate 格式为 YYYY-MM-DD
 */
export const getSchedulesByDate = (scheduleDate: string) => {
  return request.get('/api/front/schedule/date', {
    params: { scheduleDate },
  })
}

/**
 * 根据日期范围批量获取日程列表（优化性能）
 * @param startDate 开始日期，格式为 YYYY-MM-DD
 * @param endDate 结束日期，格式为 YYYY-MM-DD
 */
export const getSchedulesByDateRange = (startDate: string, endDate: string) => {
  return request.get('/api/front/schedule/range', {
    params: { startDate, endDate },
  })
}

/**
 * 分页查询日程列表
 * @param params pageNum/pageSize
 * @param query 查询条件（title、scheduleDate 等）
 */
export const listSchedules = (params: { pageNum?: number; pageSize?: number }, query: any) => {
  const { pageNum = 1, pageSize = 10 } = params
  return request.post('/api/front/schedule/list', query, {
    params: { pageNum, pageSize },
  })
}

/**
 * 获取日程详情
 */
export const getScheduleById = (id: number) => {
  return request.get(`/api/front/schedule/${id}`)
}

/**
 * 创建日程
 */
export const createSchedule = (data: any) => {
  return request.post('/api/front/schedule', data)
}

/**
 * 更新日程
 */
export const updateSchedule = (data: any) => {
  return request.put('/api/front/schedule', data)
}

/**
 * 删除日程（逻辑删除）
 */
export const deleteSchedule = (id: number) => {
  return request.delete(`/api/front/schedule/${id}`)
}
