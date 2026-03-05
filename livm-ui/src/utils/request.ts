import axios from 'axios'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useUserStore } from '@/stores/user'
import { analyzeError, ErrorType, formatErrorMessage } from './errorHandler'

// 创建 Axios 实例
const service = axios.create({
  // 不配置 baseURL，直接在各个 API 中写完整路径，例如：/api/front/notes
  // 将全局超时时间适当放宽，避免正常稍慢接口频繁被判定为“网络超时”
  timeout: 20000,
})

// 请求拦截器：自动携带 token（从用户状态中获取）
service.interceptors.request.use(
  (config) => {
    try {
      const userStore = useUserStore()
      const token = userStore.token
      if (token && config.headers) {
        config.headers.Authorization = `Bearer ${token}`
      }
    } catch {
      // 在 Pinia 尚未初始化或发生异常时，静默降级
    }
    return config
  },
  (error) => {
    return Promise.reject(error)
  },
)

// 响应拦截器：统一处理业务 code 和常见 HTTP 错误
service.interceptors.response.use(
  (response) => {
    // 如果是 blob 响应（文件下载），直接返回 blob 对象
    if (response.config.responseType === 'blob' || response.data instanceof Blob) {
      return response.data
    }
    
    // 后端统一返回结构：{ code, message, data }
    const res = response.data
    // 如果后端没有包装，直接返回原始响应
    if (res === undefined || res.code === undefined) {
      return response
    }
    if (res.code !== 200) {
      const errorInfo = analyzeError({ code: res.code, message: res.message || res.msg })
      const message = formatErrorMessage(errorInfo)
      ElMessage.error({
        message: message,
        duration: 4000,
        showClose: true,
      })
      return Promise.reject(new Error(res.message || res.msg || '请求失败'))
    }
    // 直接返回 data，方便前端使用（注意：这里返回的是 res.data，不是整个 res）
    return res.data
  },
  (error) => {
    const errorInfo = analyzeError(error)
    const message = formatErrorMessage(errorInfo)
    
    // 获取请求URL，判断是否为轮询接口（例如未读消息轮询）
    const requestUrl = error.config?.url || ''
    const isPollingRequest = requestUrl.includes('/notifications/unread-count')

    // 根据错误类型进行不同处理
    switch (errorInfo.type) {
      case ErrorType.AUTH:
        // 401错误：清除用户状态
        try {
          const userStore = useUserStore()
          if (userStore.isLoggedIn) {
            userStore.logout()
          }
        } catch {
          // 如果用户状态未初始化，忽略
        }
        
        // 如果是轮询接口的401错误，静默处理，不显示错误提示
        if (isPollingRequest) {
          // 静默处理，直接返回错误，让调用方处理
          return Promise.reject(error)
        }
        
        // 其他接口的401错误：提示后跳转登录（带 redirect）
        ElMessage.error({
          message: errorInfo.message,
          duration: 3000,
          showClose: true,
        })
        // 延迟跳转，让用户看到错误提示
        setTimeout(() => {
          const current = window.location.pathname + window.location.search + window.location.hash
          const redirect = encodeURIComponent(current)
          window.location.href = `/login?redirect=${redirect}`
        }, 1000)
        break

      case ErrorType.PERMISSION:
        // 403错误：权限不足
        ElMessage.warning({
          message: message,
          duration: 4000,
          showClose: true,
        })
        break

      case ErrorType.NETWORK:
        // 轮询接口的网络/超时错误：静默处理，避免频繁打扰用户
        if (isPollingRequest) {
          if (import.meta.env.DEV) {
            console.warn('轮询接口网络异常，已静默处理：', {
              url: requestUrl,
              detail: errorInfo,
            })
          }
          return Promise.reject(error)
        }

        // 普通接口的网络错误：提供重试建议
        ElMessage.error({
          message: message,
          duration: 5000,
          showClose: true,
        })
        break

      case ErrorType.SERVER:
        // 服务器错误：提供重试建议
        ElMessage.error({
          message: message,
          duration: 5000,
          showClose: true,
        })
        break

      case ErrorType.NOT_FOUND:
        // 404错误：资源不存在
        ElMessage.warning({
          message: errorInfo.message,
          duration: 3000,
          showClose: true,
        })
        break

      case ErrorType.VALIDATION:
        // 参数验证错误
        ElMessage.warning({
          message: errorInfo.message,
          duration: 4000,
          showClose: true,
        })
        break

      default:
        // 其他错误
        ElMessage.error({
          message: message,
          duration: 4000,
          showClose: true,
        })
    }

    // 开发环境：在控制台输出详细错误信息
    if (import.meta.env.DEV) {
      console.error('请求错误详情：', {
        type: errorInfo.type,
        message: errorInfo.message,
        suggestion: errorInfo.suggestion,
        code: errorInfo.code,
        originalError: errorInfo.originalError,
      })
    }

    return Promise.reject(error)
  },
)

export default service
