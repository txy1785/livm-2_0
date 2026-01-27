import request from '@/utils/request'

export interface FinanceCategory {
  id: number
  userId: number
  categoryName: string
  categoryType: number  // 1-收入，2-支出
  icon?: string
  color?: string
  sort: number
  createTime: string
  updateTime: string
}

export interface FinanceCategoryDTO {
  id?: number
  categoryName: string
  categoryType: number
  icon?: string
  color?: string
  sort?: number
}

/**
 * 获取分类列表
 */
export const listCategories = (): Promise<FinanceCategory[]> => {
  return request.get('/api/front/finance/categories')
}

/**
 * 根据类型获取分类列表
 * 
 * 为什么单独提供一个接口？
 * - 前端经常需要按类型查询（收入分类、支出分类）
 * - 避免前端过滤，提高性能
 */
export const listCategoriesByType = (categoryType: number): Promise<FinanceCategory[]> => {
  return request.get('/api/front/finance/categories/by-type', {
    params: { categoryType },
  })
}

/**
 * 获取分类详情
 */
export const getCategory = (id: number): Promise<FinanceCategory> => {
  return request.get(`/api/front/finance/categories/${id}`)
}

/**
 * 创建分类
 */
export const createCategory = (data: FinanceCategoryDTO): Promise<number> => {
  return request.post('/api/front/finance/categories', data)
}

/**
 * 更新分类
 */
export const updateCategory = (id: number, data: FinanceCategoryDTO): Promise<boolean> => {
  return request.put(`/api/front/finance/categories/${id}`, data)
}

/**
 * 删除分类
 */
export const deleteCategory = (id: number): Promise<boolean> => {
  return request.delete(`/api/front/finance/categories/${id}`)
}