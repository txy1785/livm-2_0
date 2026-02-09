import request from '@/utils/request'

/**
 * 体重记录接口
 */
export interface HealthWeight {
  id: number
  userId: number
  recordDate: string
  weight: number
  bodyFatRate?: number
  remark?: string
  createTime: string
  updateTime: string
}

/**
 * 创建体重记录DTO
 */
export interface HealthWeightCreateDTO {
  recordDate: string
  weight: number
  bodyFatRate?: number
  remark?: string
}

/**
 * 更新体重记录DTO
 */
export interface HealthWeightUpdateDTO {
  recordDate: string
  weight: number
  bodyFatRate?: number
  remark?: string
}

/**
 * 分页查询体重记录
 */
export const pageWeightRecords = (
  pageNum: number,
  pageSize: number,
  startDate?: string,
  endDate?: string,
) => {
  return request.post('/api/front/health/weight/page', null, {
    params: { pageNum, pageSize, startDate, endDate },
  })
}

/**
 * 获取体重记录详情
 */
export const getWeightRecord = (id: number) => {
  return request.get(`/api/front/health/weight/${id}`)
}

/**
 * 创建体重记录
 */
export const createWeightRecord = (data: HealthWeightCreateDTO) => {
  return request.post('/api/front/health/weight', data)
}

/**
 * 更新体重记录
 */
export const updateWeightRecord = (id: number, data: HealthWeightUpdateDTO) => {
  return request.put(`/api/front/health/weight/${id}`, data)
}

/**
 * 删除体重记录
 */
export const deleteWeightRecord = (id: number) => {
  return request.delete(`/api/front/health/weight/${id}`)
}

/**
 * 获取最新体重
 */
export const getLatestWeight = () => {
  return request.get('/api/front/health/weight/latest')
}

/**
 * 获取平均体重
 */
export const getAverageWeight = (startDate?: string, endDate?: string) => {
  return request.get('/api/front/health/weight/average', {
    params: { startDate, endDate },
  })
}

/**
 * 获取体重趋势
 */
export const getWeightTrend = (startDate?: string, endDate?: string) => {
  return request.get('/api/front/health/weight/trend', {
    params: { startDate, endDate },
  })
}

/**
 * 获取体重目标进度
 */
export const getWeightGoalProgress = (targetWeight: number) => {
  return request.get('/api/front/health/weight/goal-progress', {
    params: { targetWeight },
  })
}
