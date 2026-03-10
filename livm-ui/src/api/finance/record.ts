import request from '@/utils/request'

export interface FinanceRecord {
  id: number
  userId: number
  accountId: number
  categoryId: number
  recordType: number  // 1-收入，2-支出
  amount: number
  recordDate: string  // YYYY-MM-DD 格式
  remark?: string
  createTime: string
  updateTime: string
}

export interface FinanceRecordDTO {
  id?: number
  accountId: number
  categoryId: number
  recordType: number
  amount: number
  recordDate: string  // YYYY-MM-DD 格式
  remark?: string
}

/**
 * 分页查询参数
 * 为什么定义接口？
 * - 类型安全
 * - 代码提示
 */
export interface RecordQueryParams {
  pageNum?: number
  pageSize?: number
  accountId?: number
  categoryId?: number
  recordType?: number
  startDate?: string  // YYYY-MM-DD
  endDate?: string    // YYYY-MM-DD
}

export interface FinanceRecordPageVO<T> {
  pageData: {
    records: T[]
    total: number
    size: number
    current: number
  }
  totalAmount?: number
  totalIncome?: number
  totalSpend?: number
  totalBalance?: number
}

/**
 * 分页查询记录
 * 
 * 为什么使用 POST？
 * - 查询条件较多，使用 POST 可以在请求体中传递复杂对象
 * - 避免 URL 过长
 */
export const pageRecords = (params: RecordQueryParams): Promise<FinanceRecordPageVO<FinanceRecord>> => {
  const { pageNum = 1, pageSize = 10, ...query } = params
  return request.post('/api/front/finance/records/page', query, {
    params: { pageNum, pageSize },
  })
}

/**
 * 获取记录详情
 */
export const getRecord = (id: number): Promise<FinanceRecord> => {
  return request.get(`/api/front/finance/records/${id}`)
}

/**
 * 创建记录
 */
export const createRecord = (data: FinanceRecordDTO): Promise<number> => {
  return request.post('/api/front/finance/records', data)
}

/**
 * 更新记录
 */
export const updateRecord = (id: number, data: FinanceRecordDTO): Promise<boolean> => {
  return request.put(`/api/front/finance/records/${id}`, data)
}

/**
 * 删除记录
 */
export const deleteRecord = (id: number): Promise<boolean> => {
  return request.delete(`/api/front/finance/records/${id}`)
}

/**
 * 统计总金额
 */
export const sumAmount = (
  recordType: number,
  startDate?: string,
  endDate?: string
): Promise<number> => {
  return request.get('/api/front/finance/records/sum', {
    params: { recordType, startDate, endDate },
  })
}

/**
 * 按分类统计金额
 * 
 * 为什么返回 Map？
 * - Map<分类ID, 金额> 便于前端展示
 * - 前端可以根据分类ID查询分类名称
 */
export const sumAmountByCategory = (
  recordType: number,
  startDate?: string,
  endDate?: string
): Promise<Record<number, number>> => {
  return request.get('/api/front/finance/records/sum-by-category', {
    params: { recordType, startDate, endDate },
  })
}