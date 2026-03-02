/**
 * 批量操作工具类
 * 提供批量操作的进度管理和反馈
 */

export interface BatchOperationItem<T = any> {
  id: string | number
  data: T
  status: 'pending' | 'processing' | 'success' | 'error'
  error?: string
}

export interface BatchOperationProgress {
  total: number
  completed: number
  success: number
  failed: number
  currentItem?: string
}

export interface BatchOperationOptions<T = any> {
  items: T[]
  operation: (item: T, index: number) => Promise<any>
  getItemId: (item: T) => string | number
  getItemName?: (item: T) => string
  onProgress?: (progress: BatchOperationProgress) => void
  onItemComplete?: (item: T, success: boolean, error?: any) => void
}

/**
 * 执行批量操作
 */
export async function executeBatchOperation<T = any>(
  options: BatchOperationOptions<T>
): Promise<{ success: number; failed: number; errors: Array<{ item: T; error: any }> }> {
  const {
    items,
    operation,
    getItemId,
    getItemName = (item) => String(getItemId(item)),
    onProgress,
    onItemComplete,
  } = options

  const total = items.length
  let completed = 0
  let success = 0
  let failed = 0
  const errors: Array<{ item: T; error: any }> = []

  // 初始化进度
  const operationItems: BatchOperationItem<T>[] = items.map((item) => ({
    id: getItemId(item),
    data: item,
    status: 'pending' as const,
  }))

  // 更新进度
  const updateProgress = (currentItemName?: string) => {
    if (onProgress) {
      onProgress({
        total,
        completed,
        success,
        failed,
        currentItem: currentItemName,
      })
    }
  }

  // 顺序执行操作（避免并发过多）
  for (let i = 0; i < operationItems.length; i++) {
    const opItem = operationItems[i]
    opItem.status = 'processing'
    const itemName = getItemName(opItem.data)
    updateProgress(itemName)

    try {
      await operation(opItem.data, i)
      opItem.status = 'success'
      success++
      if (onItemComplete) {
        onItemComplete(opItem.data, true)
      }
    } catch (error: any) {
      opItem.status = 'error'
      opItem.error = error.message || String(error)
      failed++
      errors.push({ item: opItem.data, error })
      if (onItemComplete) {
        onItemComplete(opItem.data, false, error)
      }
    } finally {
      completed++
      updateProgress()
    }
  }

  return { success, failed, errors }
}

/**
 * 批量操作进度计算百分比
 */
export function calculateProgress(progress: BatchOperationProgress): number {
  if (progress.total === 0) return 0
  return Math.round((progress.completed / progress.total) * 100)
}
