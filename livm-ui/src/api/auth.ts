import request from '@/utils/request'

/**
 * 用户登出
 */
export const logout = () => {
  return request.post('/api/auth/logout')
}

/**
 * 获取当前用户会话列表
 */
export const getSessions = () => {
  return request.get('/api/auth/sessions')
}

/**
 * 踢出指定会话
 */
export const kickoutSession = (sessionId: string) => {
  return request.delete(`/api/auth/sessions/${sessionId}`)
}

