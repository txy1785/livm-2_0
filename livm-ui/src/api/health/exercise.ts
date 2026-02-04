import request from '@/utils/request'

/**
 * 运动记录接口
 */
export interface HealthExercise {
  id: number
  userId: number
  exerciseTypeId: number
  exerciseDate: string // YYYY-MM-DD 格式
  startTime?: string // ISO 格式日期时间
  endTime?: string // ISO 格式日期时间
  duration?: number // 运动时长（分钟）
  distance?: number // 运动距离（公里）
  calories?: number // 消耗卡路里
  heartRateAvg?: number // 平均心率
  heartRateMax?: number // 最大心率
  routeData?: string // 运动轨迹（JSON字符串）
  remark?: string
  createTime: string
  updateTime: string
}

/**
 * 运动记录创建 DTO
 */
export interface HealthExerciseCreateDTO {
  exerciseTypeId: number
  exerciseDate: string // YYYY-MM-DD 格式
  startTime?: string
  endTime?: string
  duration?: number
  distance?: number
  calories?: number
  heartRateAvg?: number
  heartRateMax?: number
  routeData?: string
  remark?: string
}

/**
 * 运动记录更新 DTO
 */
export interface HealthExerciseUpdateDTO {
  id?: number
  exerciseTypeId?: number
  exerciseDate?: string
  startTime?: string
  endTime?: string
  duration?: number
  distance?: number
  calories?: number
  heartRateAvg?: number
  heartRateMax?: number
  routeData?: string
  remark?: string
}

/**
 * 分页查询参数
 */
export interface ExerciseQueryParams {
  pageNum?: number
  pageSize?: number
  exerciseTypeId?: number
  startDate?: string // YYYY-MM-DD
  endDate?: string // YYYY-MM-DD
}

/**
 * 分页查询运动记录
 */
export const pageExerciseRecords = (params: ExerciseQueryParams) => {
  const { pageNum = 1, pageSize = 10, ...query } = params
  // 后端使用 @RequestParam 接收 pageNum/pageSize/exerciseTypeId/startDate/endDate，统一放到 params 里
  return request.post('/api/front/health/exercises/page', null, {
    params: { pageNum, pageSize, ...query },
  })
}

/**
 * 获取运动记录详情
 */
export const getExerciseRecord = (id: number): Promise<HealthExercise> => {
  return request.get(`/api/front/health/exercises/${id}`)
}

/**
 * 创建运动记录
 */
export const createExerciseRecord = (data: HealthExerciseCreateDTO): Promise<number> => {
  return request.post('/api/front/health/exercises', data)
}

/**
 * 更新运动记录
 */
export const updateExerciseRecord = (
  id: number,
  data: HealthExerciseUpdateDTO,
): Promise<boolean> => {
  return request.put(`/api/front/health/exercises/${id}`, data)
}

/**
 * 删除运动记录
 */
export const deleteExerciseRecord = (id: number): Promise<boolean> => {
  return request.delete(`/api/front/health/exercises/${id}`)
}

/**
 * 获取总运动时长
 */
export const getTotalExerciseDuration = (
  startDate?: string,
  endDate?: string,
): Promise<number> => {
  return request.get('/api/front/health/exercises/total-duration', {
    params: { startDate, endDate },
  })
}

/**
 * 获取总消耗卡路里
 */
export const getTotalCalories = (startDate?: string, endDate?: string): Promise<number> => {
  return request.get('/api/front/health/exercises/total-calories', {
    params: { startDate, endDate },
  })
}

/**
 * 按运动类型统计运动次数
 */
export const getExerciseCountByType = (
  startDate?: string,
  endDate?: string,
): Promise<Record<number, number>> => {
  return request.get('/api/front/health/exercises/count-by-type', {
    params: { startDate, endDate },
  })
}

/**
 * 按日期获取运动时长（用于图表展示）
 */
export const getExerciseDurationByDate = (
  startDate: string,
  endDate: string,
): Promise<Record<string, number>> => {
  return request.get('/api/front/health/exercises/duration-by-date', {
    params: { startDate, endDate },
  })
}

