import request from '@/utils/request'

/**
 * 报表汇总数据
 */
export interface FinanceSummary {
  incomeTotal: number      // 收入总额
  expenseTotal: number     // 支出总额
  balance: number          // 结余
  incomeByCategory: Record<number, number>  // 按分类统计收入
  expenseByCategory: Record<number, number>  // 按分类统计支出
  startDate: string
  endDate: string
}

/**
 * 月度趋势数据
 */
export interface MonthlyTrend {
  [month: string]: number  // "01": 1000, "02": 2000, ...
}

/**
 * 获取报表汇总数据
 */
export const getSummary = (
  startDate?: string,
  endDate?: string
): Promise<FinanceSummary> => {
  return request.get('/api/front/finance/reports/summary', {
    params: { startDate, endDate },
  })
}

/**
 * 获取月度收支趋势
 */
export const getMonthlyTrend = (
  recordType: number,
  year: number
): Promise<MonthlyTrend> => {
  return request.get('/api/front/finance/reports/monthly-trend', {
    params: { recordType, year },
  })
}