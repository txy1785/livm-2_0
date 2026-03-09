import request from '@/utils/request'

export interface AiChatRequest {
  message: string
  sessionId?: string
  scene?: string
}

/**
 * 与 LIVM AI 生活助手进行对话（非流式）
 */
export const chatWithAi = (data: AiChatRequest) => {
  // AI 大模型响应可能略慢，这里单独将超时时间放宽到 60 秒，避免被默认 10 秒超时打断
  return request.post('/api/front/ai/chat', data, {
    timeout: 60000,
  })
}

/**
 * 与 LIVM AI 生活助手进行对话（流式）
 * 后端接口：POST /api/front/ai/chat/stream（text/event-stream）
 */
export async function chatWithAiStream(
  data: AiChatRequest,
  onChunk: (chunk: string) => void,
): Promise<void> {
  const token = localStorage.getItem('token')
  const response = await fetch('/api/front/ai/chat/stream', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: JSON.stringify(data),
  })

  if (!response.ok || !response.body) {
    throw new Error('STREAM_REQUEST_FAILED')
  }

  const reader = response.body.getReader()
  const decoder = new TextDecoder('utf-8')
  let pending = ''

  const consumeLines = (text: string, isFinal = false) => {
    pending += text
    const lines = pending.split(/\r?\n/)
    if (!isFinal) {
      pending = lines.pop() || ''
    } else {
      pending = ''
    }

    let hasSseData = false
    for (const line of lines) {
      if (line.startsWith('data:')) {
        hasSseData = true
        let chunk = line.slice(5)
        // SSE 规范里 data: 后允许一个空格，去掉一个即可，不要 trimStart 破坏正文格式
        if (chunk.startsWith(' ')) {
          chunk = chunk.slice(1)
        }
        if (chunk === '[DONE]') {
          continue
        }
        // 空 data 行用于表达换行语义（Markdown 结构依赖它）
        if (chunk === '') {
          onChunk('\n')
          continue
        }
        onChunk(chunk)
      }
    }

    // 兜底：非 SSE 文本流
    if (!hasSseData) {
      const raw = lines.join('\n')
      if (raw) {
        onChunk(raw)
      }
    }
  }

  while (true) {
    const { done, value } = await reader.read()
    if (done) break
    const text = decoder.decode(value, { stream: true })
    consumeLines(text)
  }

  // flush decoder + 处理尾部残留
  const tail = decoder.decode()
  consumeLines(tail, true)
}

