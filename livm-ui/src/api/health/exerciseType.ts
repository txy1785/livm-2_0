import request from '@/utils/request'

/**
 * 运动类型接口
 */
export interface HealthExerciseType {
  id: number
  typeName: string
  unit?: string
  icon?: string
  sort: number
  createTime: string
  updateTime: string
}

/**
 * 获取所有运动类型列表
 */
export const listExerciseTypes = (): Promise<HealthExerciseType[]> => {
  return request.get('/api/front/health/exercise-types')
}

