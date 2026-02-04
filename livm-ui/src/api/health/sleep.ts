import request from '@/utils/request'

/**
 * 睡眠记录接口
 */
export interface HealthSleep {
  id: number
  userId: number
  sleepDate: string // YYYY-MM-DD 格式
  bedtime: string // ISO 格式日期时间
  wakeTime: string // ISO 格式日期时间
  sleepDuration: number // 睡眠时长（分钟）
  qualityScore?: number // 睡眠质量评分：1-5分
  remark?: string
  createTime: string
  updateTime: string
}

/**
 * 睡眠记录创建 DTO
 */
export interface HealthSleepCreateDTO {
  sleepDate: string // YYYY-MM-DD 格式
  bedtime: string // ISO 格式日期时间
  wakeTime: string // ISO 格式日期时间
  qualityScore?: number
  remark?: string
}

/**
 * 睡眠记录更新 DTO
 */
export interface HealthSleepUpdateDTO {
  id?: number
  sleepDate?: string
  bedtime?: string
  wakeTime?: string
  qualityScore?: number
  remark?: string
}

/**
 * 分页查询参数
 */
export interface SleepQueryParams {
  pageNum?: number
  pageSize?: number
  startDate?: string // YYYY-MM-DD
  endDate?: string // YYYY-MM-DD
}

/**
 * 分页查询睡眠记录
 */
export const pageSleepRecords = (params: SleepQueryParams) => {
  const { pageNum = 1, pageSize = 10, ...query } = params
  // 后端使用 @RequestParam 接收 pageNum/pageSize/startDate/endDate，统一放到 params 里
  return request.post('/api/front/health/sleep/page', null, {
    params: { pageNum, pageSize, ...query },
  })
}

/**
 * 获取睡眠记录详情
 */
export const getSleepRecord = (id: number): Promise<HealthSleep> => {
  return request.get(`/api/front/health/sleep/${id}`)
}

/**
 * 创建睡眠记录
 */
export const createSleepRecord = (data: HealthSleepCreateDTO): Promise<number> => {
  return request.post('/api/front/health/sleep', data)
}

/**
 * 更新睡眠记录
 */
export const updateSleepRecord = (id: number, data: HealthSleepUpdateDTO): Promise<boolean> => {
  return request.put(`/api/front/health/sleep/${id}`, data)
}

/**
 * 删除睡眠记录
 */
export const deleteSleepRecord = (id: number): Promise<boolean> => {
  return request.delete(`/api/front/health/sleep/${id}`)
}

/**
 * 获取平均睡眠时长
 */
export const getAverageSleepDuration = (
  startDate?: string,
  endDate?: string,
): Promise<number> => {
  return request.get('/api/front/health/sleep/average-duration', {
    params: { startDate, endDate },
  })
}

/**
 * 获取睡眠记录数量
 */
export const countSleepRecords = (startDate?: string, endDate?: string): Promise<number> => {
  return request.get('/api/front/health/sleep/count', {
    params: { startDate, endDate },
  })
}

/**
 * 按日期获取睡眠时长（用于图表展示）
 */
export const getSleepDurationByDate = (
  startDate: string,
  endDate: string,
): Promise<Record<string, number>> => {
  return request.get('/api/front/health/sleep/duration-by-date', {
    params: { startDate, endDate },
  })
}

