import axios from 'axios'

// 创建 Axios 实例
const service = axios.create({
  // 不配置 baseURL，直接在各个 API 中写完整路径，例如：/api/front/notes
  timeout: 10000,
})

// 请求拦截器：自动携带 token
service.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token')
    if (token && config.headers) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  },
  (error) => {
    return Promise.reject(error)
  },
)

// 响应拦截器：统一处理业务 code 和 401/403
service.interceptors.response.use(
  (response) => {
    // 后端统一返回结构：{ code, msg, data }
    const res = response.data
    // 如果后端没有包装，直接返回原始响应
    if (res === undefined || res.code === undefined) {
      return response
    }
    if (res.code !== 200) {
      // 业务错误，抛给调用方处理（前端用 ElMessage 提示）
      return Promise.reject(new Error(res.msg || '请求失败'))
    }
    // 直接返回 data，方便前端使用（注意：这里返回的是 res.data，不是整个 res）
    return res.data
  },
  (error) => {
    if (error.response) {
      const status = error.response.status
      if (status === 401 || status === 403) {
        // 未登录或无权限，跳转到登录页（根据你的路由实际调整）
        window.location.href = '/login'
      }
    }
    return Promise.reject(error)
  },
)

export default service
