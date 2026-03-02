/**
 * 错误处理工具类
 * 提供统一的错误分类和处理逻辑
 */

export enum ErrorType {
  NETWORK = 'NETWORK', // 网络错误
  AUTH = 'AUTH', // 认证错误
  PERMISSION = 'PERMISSION', // 权限错误
  NOT_FOUND = 'NOT_FOUND', // 资源不存在
  VALIDATION = 'VALIDATION', // 参数验证错误
  SERVER = 'SERVER', // 服务器错误
  UNKNOWN = 'UNKNOWN', // 未知错误
}

export interface ErrorInfo {
  type: ErrorType
  message: string
  suggestion?: string
  code?: number | string
  originalError?: any
}

/**
 * 分析错误类型
 */
export function analyzeError(error: any): ErrorInfo {
  // 网络错误
  if (!error.response) {
    if (error.code === 'ECONNABORTED' || error.message?.includes('timeout')) {
      return {
        type: ErrorType.NETWORK,
        message: '请求超时，请检查网络连接',
        suggestion: '请检查您的网络连接，或稍后重试',
        originalError: error,
      }
    }
    if (error.message?.includes('Network Error') || error.message?.includes('Failed to fetch')) {
      return {
        type: ErrorType.NETWORK,
        message: '网络连接失败',
        suggestion: '请检查您的网络连接，或稍后重试',
        originalError: error,
      }
    }
  }

  // HTTP 错误
  if (error.response) {
    const status = error.response.status
    const data = error.response.data
    const message = data?.message || data?.msg || error.message

    switch (status) {
      case 401:
        return {
          type: ErrorType.AUTH,
          message: message || '未登录或登录已过期',
          suggestion: '请重新登录',
          code: status,
          originalError: error,
        }
      case 403:
        return {
          type: ErrorType.PERMISSION,
          message: message || '没有权限执行此操作',
          suggestion: '请联系管理员获取权限',
          code: status,
          originalError: error,
        }
      case 404:
        return {
          type: ErrorType.NOT_FOUND,
          message: message || '请求的资源不存在',
          suggestion: '请检查请求的地址是否正确',
          code: status,
          originalError: error,
        }
      case 400:
      case 422:
        return {
          type: ErrorType.VALIDATION,
          message: message || '请求参数错误',
          suggestion: '请检查输入的内容是否正确',
          code: status,
          originalError: error,
        }
      case 500:
      case 502:
      case 503:
      case 504:
        return {
          type: ErrorType.SERVER,
          message: message || '服务器错误',
          suggestion: '服务器暂时无法处理请求，请稍后重试',
          code: status,
          originalError: error,
        }
      default:
        return {
          type: ErrorType.UNKNOWN,
          message: message || '发生未知错误',
          suggestion: '请稍后重试，如问题持续存在，请联系管理员',
          code: status,
          originalError: error,
        }
    }
  }

  // 业务错误（后端返回的 code !== 200）
  if (error.code && error.code !== 200) {
    return {
      type: ErrorType.VALIDATION,
      message: error.message || error.msg || '操作失败',
      suggestion: '请检查输入内容或稍后重试',
      code: error.code,
      originalError: error,
    }
  }

  // 未知错误
  return {
    type: ErrorType.UNKNOWN,
    message: error.message || '发生未知错误',
    suggestion: '请稍后重试，如问题持续存在，请联系管理员',
    originalError: error,
  }
}

/**
 * 获取错误图标类型（用于 Element Plus Message）
 */
export function getErrorIconType(errorType: ErrorType): 'error' | 'warning' | 'info' {
  switch (errorType) {
    case ErrorType.NETWORK:
    case ErrorType.SERVER:
      return 'error'
    case ErrorType.AUTH:
    case ErrorType.PERMISSION:
      return 'warning'
    default:
      return 'error'
  }
}

/**
 * 格式化错误消息（包含建议）
 */
export function formatErrorMessage(errorInfo: ErrorInfo): string {
  if (errorInfo.suggestion) {
    return `${errorInfo.message}\n提示：${errorInfo.suggestion}`
  }
  return errorInfo.message
}
