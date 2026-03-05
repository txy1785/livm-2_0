import request from '@/utils/request'

/**
 * 账户信息接口
 * 为什么定义接口？
 * - TypeScript 类型检查
 * - IDE 代码提示
 * - 文档作用
 */
export interface FinanceAccount {
    id: number
    userId: number
    accountName: string
    accountType: number  // 1-银行卡，2-支付宝，3-微信，4-现金，5-其他
    balance: number
    remark?: string
    sort: number
    isDefault?: number // 0-普通账户，1-默认账户
    createTime: string
    updateTime: string
  }
  
  /**
   * 账户创建/更新 DTO
   * 为什么单独定义 DTO？
   * - 创建时不需要 id、createTime 等字段
   * - 类型更精确
   */
  export interface FinanceAccountDTO {
    id?: number
    accountName: string
    accountType: number
    balance?: number
    remark?: string
    sort?: number
    isDefault?: number // 0-普通账户，1-默认账户
  }
  
  /**
   * 获取账户列表
   * 
   * 为什么使用 async/await？
   * - 代码更清晰，避免回调地狱
   * - 错误处理更方便
   * 
   * 为什么返回 Promise？
   * - 异步操作，需要等待服务器响应
   */
  export const listAccounts = (): Promise<FinanceAccount[]> => {
    return request.get('/api/front/finance/accounts')
  }
  
  /**
   * 获取账户详情
   * 
   * 为什么参数是 number 类型？
   * - TypeScript 类型检查
   * - 防止传递错误类型
   */
  export const getAccount = (id: number): Promise<FinanceAccount> => {
    return request.get(`/api/front/finance/accounts/${id}`)
  }
  
  /**
   * 创建账户
   * 
   * 为什么参数是 DTO 而不是完整的 Account？
   * - 前端不需要传递 id、userId 等字段
   * - 类型更精确，避免传递错误字段
   */
  export const createAccount = (data: FinanceAccountDTO): Promise<number> => {
    return request.post('/api/front/finance/accounts', data)
  }
  
  /**
   * 更新账户
   */
  export const updateAccount = (id: number, data: FinanceAccountDTO): Promise<boolean> => {
    return request.put(`/api/front/finance/accounts/${id}`, data)
  }
  
  /**
   * 删除账户
   */
  export const deleteAccount = (id: number): Promise<boolean> => {
    return request.delete(`/api/front/finance/accounts/${id}`)
  }

  /**
   * 账户转账
   */
  export interface TransferDTO {
    fromAccountId: number
    toAccountId: number
    amount: number
    transferDate: string
    remark?: string
  }

  export const transferAccount = (data: TransferDTO): Promise<boolean> => {
    return request.post('/api/front/finance/accounts/transfer', data)
  }