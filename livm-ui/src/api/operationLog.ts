import request from '@/utils/request'

/**
 * 操作日志接口
 */
export interface OperationLog {
  id: number
  userId: number
  username: string
  operationType: number // 1-登录，2-登出，3-新增，4-修改，5-删除，6-查询
  operationModule: string
  operationContent: string
  requestMethod: string
  requestUrl: string
  requestParams?: string
  clientIp: string
  operationResult: number // 1-成功，0-失败
  errorMessage?: string
  duration?: number
  createTime: string
}

/**
 * 分页查询操作日志
 */
export const pageOperationLogs = (
  pageNum: number,
  pageSize: number,
  userId?: number,
  module?: string,
  type?: number,
  startDate?: string,
  endDate?: string,
) => {
  return request.get('/api/front/operation-logs/page', {
    params: { pageNum, pageSize, userId, module, type, startDate, endDate },
  })
}
