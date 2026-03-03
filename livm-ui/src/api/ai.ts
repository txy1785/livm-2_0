import request from '@/utils/request'

/**
 * 与 LIVM AI 生活助手进行对话（支持智能创建日程等场景）
 * 后端接口：POST /api/front/ai/chat
 */
export const chatWithAi = (data: { message: string; sessionId?: string; scene?: string }) => {
  // AI 大模型响应可能略慢，这里单独将超时时间放宽到 60 秒，避免被默认 10 秒超时打断
  return request.post('/api/front/ai/chat', data, {
    timeout: 60000,
  })
}

