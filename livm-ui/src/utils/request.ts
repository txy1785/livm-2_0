import axios from 'axios'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/stores/user'

// 创建 Axios 实例
const service = axios.create({
  // 不配置 baseURL，直接在各个 API 中写完整路径，例如：/api/front/notes
  timeout: 10000,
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
      const msg = res.message || res.msg || '请求失败'
      ElMessage.error(msg)
      return Promise.reject(new Error(msg))
    }
    // 直接返回 data，方便前端使用（注意：这里返回的是 res.data，不是整个 res）
    return res.data
  },
  (error) => {
    if (error.response) {
      const status = error.response.status
      const res = error.response.data

      const baseMsg = res?.message || res?.msg
      let friendly = baseMsg

      if (status === 401) {
        friendly = baseMsg || '未登录或登录已过期，请重新登录'
        ElMessage.error(friendly)
        window.location.href = '/login'
      } else if (status === 403) {
        friendly = baseMsg || '没有权限执行此操作'
        ElMessage.error(friendly)
      } else if (status === 404) {
        friendly = baseMsg || '请求的资源不存在'
        ElMessage.error(friendly)
      } else if (status >= 500) {
        friendly = baseMsg || '服务器开小差了，请稍后重试'
        ElMessage.error(friendly)
      } else if (baseMsg) {
        ElMessage.error(baseMsg)
      }
    }
    return Promise.reject(error)
  },
)

export default service
