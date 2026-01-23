import request from '@/utils/request'

/**
 * 获取仪表盘汇总数据
 */
export const getDashboardSummary = () => 
  request.get('/api/front/dashboard/summary')