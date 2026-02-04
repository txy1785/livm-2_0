import request from '@/utils/request'

/**
 * 健康报告汇总数据
 */
export interface HealthSummary {
  averageSleepDuration: number // 平均睡眠时长（分钟）
  sleepRecordCount: number // 睡眠记录数量
  totalExerciseDuration: number // 总运动时长（分钟）
  totalCalories: number // 总消耗卡路里
  exerciseCountByType: Record<number, number> // 按运动类型统计运动次数
  startDate: string
  endDate: string
}

/**
 * 获取健康报告汇总数据
 */
export const getHealthSummary = (
  startDate?: string,
  endDate?: string,
): Promise<HealthSummary> => {
  return request.get('/api/front/health/reports/summary', {
    params: { startDate, endDate },
  })
}

