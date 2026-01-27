import request from '@/utils/request'

export interface FinanceBudget {
  id: number
  userId: number
  categoryId?: number  // NULL 表示总预算
  budgetType: number   // 1-月度，2-年度
  budgetAmount: number
  budgetYear: number
  budgetMonth?: number  // 年度预算时为 NULL
  createTime: string
  updateTime: string
}

export interface FinanceBudgetDTO {
  id?: number
  categoryId?: number
  budgetType: number
  budgetAmount: number
  budgetYear: number
  budgetMonth?: number
}

/**
 * 获取预算列表
 */
export const listBudgets = (
  budgetYear?: number,
  budgetMonth?: number
): Promise<FinanceBudget[]> => {
  return request.get('/api/front/finance/budgets', {
    params: { budgetYear, budgetMonth },
  })
}

/**
 * 获取预算详情
 */
export const getBudget = (id: number): Promise<FinanceBudget> => {
  return request.get(`/api/front/finance/budgets/${id}`)
}

/**
 * 创建预算
 */
export const createBudget = (data: FinanceBudgetDTO): Promise<number> => {
  return request.post('/api/front/finance/budgets', data)
}

/**
 * 更新预算
 */
export const updateBudget = (id: number, data: FinanceBudgetDTO): Promise<boolean> => {
  return request.put(`/api/front/finance/budgets/${id}`, data)
}

/**
 * 删除预算
 */
export const deleteBudget = (id: number): Promise<boolean> => {
  return request.delete(`/api/front/finance/budgets/${id}`)
}