import request from '@/utils/request'

/**
 * 获取今日任务列表（聚合：今日截止 + 已逾期 + 进行中）
 */
export const getTodayTasks = () => {
  return request.get('/api/front/task/today')
}

/**
 * 分页查询任务列表
 * @param params pageNum/pageSize
 * @param query 查询条件（taskName、taskType、priority、status 等）
 */
export const pageTasks = (params: { pageNum?: number; pageSize?: number }, query: any) => {
  const { pageNum = 1, pageSize = 10 } = params
  return request.post('/api/front/task/list', query, {
    params: { pageNum, pageSize },
  })
}

/**
 * 获取任务详情
 */
export const getTaskById = (id: number) => {
  return request.get(`/api/front/task/${id}`)
}

/**
 * 创建任务
 */
export const createTask = (data: any) => {
  return request.post('/api/front/task', data)
}

/**
 * 更新任务
 */
export const updateTask = (data: any) => {
  return request.put('/api/front/task', data)
}

/**
 * 更新任务状态
 */
export const updateTaskStatus = (id: number, status: number) => {
  return request.put(`/api/front/task/${id}/status`, null, {
    params: { status },
  })
}

/**
 * 设为今日待办
 */
export const setTaskAsToday = (id: number) => {
  return request.put(`/api/front/task/${id}/today`)
}

/**
 * 延期任务
 */
export const extendTask = (id: number, extendTime?: string) => {
  return request.put(`/api/front/task/${id}/extend`, null, {
    params: extendTime ? { extendTime } : {},
  })
}

/**
 * 延期任务（兼容旧命名）
 */
export const handleExtendTask = (id: number, extendTime?: string) => {
  return extendTask(id, extendTime)
}

/**
 * 删除任务（逻辑删除）
 */
export const deleteTask = (id: number) => {
  return request.delete(`/api/front/task/${id}`)
}

/**
 * 为待办安排执行时间（创建关联日程）
 */
export const createScheduleForTask = (taskId: number, data: any) => {
  return request.post(`/api/front/task/${taskId}/schedule`, data)
}

/**
 * 取消待办与日程的关联
 */
export const removeScheduleLink = (taskId: number, scheduleId: number) => {
  return request.delete(`/api/front/task/${taskId}/schedule/${scheduleId}`)
}
