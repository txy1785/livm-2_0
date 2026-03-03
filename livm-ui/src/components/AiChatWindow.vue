<template>
  <div class="ai-chat-window">
    <el-card shadow="never" class="chat-card">
      <template #header>
        <div class="chat-header">
          <div class="title">
            <span class="main-title">LIVM 智能助手</span>
            <span class="sub-title">聊一聊，帮你快速创建日程</span>
          </div>
        </div>
      </template>

      <div class="chat-body">
        <el-scrollbar ref="scrollbarRef" class="chat-scroll">
          <div class="chat-messages">
            <div v-for="msg in messages" :key="msg.id" class="chat-message-wrapper">
              <!-- 用户消息 -->
              <div v-if="msg.from === 'user' && msg.type === 'text'" class="message-row message-row-user">
                <div class="message-avatar user-avatar">我</div>
                <div class="message-bubble user-bubble">
                  <div class="message-content">
                    <span>{{ msg.content }}</span>
                  </div>
                  <div class="message-meta">
                    <span class="time">{{ msg.time }}</span>
                  </div>
                </div>
              </div>

              <!-- AI 文本消息 -->
              <div v-else-if="msg.from === 'ai' && msg.type === 'text'" class="message-row message-row-ai">
                <div class="message-avatar ai-avatar">AI</div>
                <div class="message-bubble ai-bubble">
                  <div class="message-content">
                    <span>{{ msg.content }}</span>
                  </div>
                  <div class="message-meta">
                    <span class="time">{{ msg.time }}</span>
                  </div>
                </div>
              </div>

              <!-- AI 日程确认卡片 -->
              <div
                v-else-if="msg.from === 'ai' && msg.type === 'schedule-card' && msg.data"
                class="message-row message-row-ai"
              >
                <div class="message-avatar ai-avatar">AI</div>
                <div class="message-bubble ai-bubble schedule-bubble">
                  <el-card class="schedule-card" shadow="always">
                    <div class="schedule-card-header">
                      <div class="title-row">
                        <span class="label">日程草稿</span>
                        <span class="status" :class="`status-${msg.data.status || 'pending'}`">
                          {{
                            msg.data.status === 'saved'
                              ? '已保存'
                              : msg.data.status === 'cancelled'
                                ? '已取消'
                                : '待确认'
                          }}
                        </span>
                      </div>
                      <div class="schedule-title">
                        {{ msg.data.title || '未命名日程' }}
                      </div>
                    </div>
                    <div class="schedule-card-body">
                      <div class="schedule-row">
                        <span class="label">日期</span>
                        <span class="value">{{ msg.data.scheduleDate }}</span>
                      </div>
                      <div class="schedule-row">
                        <span class="label">时间</span>
                        <span class="value">{{ msg.data.startTime }} ~ {{ msg.data.endTime }}</span>
                      </div>
                    </div>
                    <div class="schedule-card-footer">
                      <el-button
                        type="primary"
                        size="small"
                        :disabled="msg.data.status === 'saved' || msg.data.status === 'cancelled'"
                        @click="handleConfirmSchedule(msg)"
                      >
                        确认并保存
                      </el-button>
                      <el-button
                        size="small"
                        :disabled="msg.data.status === 'saved' || msg.data.status === 'cancelled'"
                        @click="handleCancelSchedule(msg)"
                      >
                        取消
                      </el-button>
                    </div>
                  </el-card>
                  <div class="message-meta">
                    <span class="time">{{ msg.time }}</span>
                  </div>
                </div>
              </div>
            </div>

            <!-- 加载中提示 -->
            <div v-if="loading" class="loading-row">
              <el-skeleton animated :loading="true" :count="1">
                <template #template>
                  <div class="skeleton-bubble"></div>
                </template>
              </el-skeleton>
            </div>

            <!-- 空状态 -->
            <div v-if="messages.length === 0 && !loading" class="empty-tip">
              <p>可以试着这样问：</p>
              <ul>
                <li>「帮我创建一个明天下午 3 点到 4 点的健身计划，标题叫做力量训练」</li>
                <li>「周六上午 9 点到 11 点安排写论文」</li>
              </ul>
            </div>
          </div>
        </el-scrollbar>
      </div>

      <div class="chat-footer">
        <el-input
          v-model="inputText"
          type="textarea"
          :rows="2"
          resize="none"
          maxlength="500"
          show-word-limit
          placeholder="和 LIVM 助手聊一聊，例如：帮我创建一个明天下午三点到四点的健身计划"
          @keydown.enter.exact.prevent="handleSend"
        />
        <div class="footer-actions">
          <el-button type="primary" :loading="loading" @click="handleSend">
            发送
          </el-button>
        </div>
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, nextTick } from 'vue'
import { ElMessage } from 'element-plus'
import { chatWithAi } from '@/api/ai'
import { createSchedule } from '@/api/schedule'

type MessageFrom = 'user' | 'ai'
type MessageType = 'text' | 'schedule-card'
type ScheduleStatus = 'pending' | 'saved' | 'cancelled'

interface ScheduleCardData {
  title: string
  scheduleDate: string
  startTime: string
  endTime: string
  status?: ScheduleStatus
}

interface ChatMessage {
  id: string
  from: MessageFrom
  type: MessageType
  time: string
  content?: string
  data?: ScheduleCardData
}

const messages = reactive<ChatMessage[]>([])
const inputText = ref('')
const loading = ref(false)
const scrollbarRef = ref()
const sessionId = ref<string | undefined>(undefined)

const formatTime = () => {
  const d = new Date()
  const hh = d.getHours().toString().padStart(2, '0')
  const mm = d.getMinutes().toString().padStart(2, '0')
  return `${hh}:${mm}`
}

const scrollToBottom = async () => {
  await nextTick()
  const scrollbar = scrollbarRef.value as any
  if (scrollbar && scrollbar.wrapRef) {
    const wrap = scrollbar.wrapRef as HTMLElement
    wrap.scrollTop = wrap.scrollHeight
  }
}

const addTextMessage = (from: MessageFrom, content: string) => {
  messages.push({
    id: `${Date.now()}-${Math.random().toString(36).slice(2)}`,
    from,
    type: 'text',
    content,
    time: formatTime(),
  })
}

const addScheduleCardMessage = (data: ScheduleCardData) => {
  messages.push({
    id: `${Date.now()}-${Math.random().toString(36).slice(2)}`,
    from: 'ai',
    type: 'schedule-card',
    data,
    time: formatTime(),
  })
}

const handleSend = async () => {
  const text = inputText.value.trim()
  if (!text) {
    ElMessage.warning('请输入内容后再发送')
    return
  }

  // 先将用户消息加入聊天流
  addTextMessage('user', text)
  inputText.value = ''
  await scrollToBottom()

  loading.value = true
  try {
    const reply = await chatWithAi({ message: text, scene: 'schedule_ai', sessionId: sessionId.value })

    // 保存 sessionId，保证多轮对话上下文连续
    if (reply && typeof (reply as any).sessionId === 'string') {
      sessionId.value = (reply as any).sessionId
    }

    // 统一将后端返回的结果转换为一个可能的“指令对象”
    let payload: any = null
    let raw: any = reply

    // 如果是 AxiosResponse 形式（包含 status 和 data），优先取 data
    if (raw && typeof raw === 'object' && 'status' in raw && 'data' in raw) {
      raw = (raw as any).data
    }

    if (typeof raw === 'string') {
      // 纯字符串：尝试当作 JSON 指令解析
      try {
        payload = JSON.parse(raw)
      } catch {
        payload = null
      }
    } else if (raw && typeof raw === 'object') {
      // 已经是对象：
      // 1. 若本身就是 { action, data } 结构，直接使用
      // 2. 若是 { reply: string }，再尝试对 reply 做一次 JSON 解析
      if ((raw as any).action && (raw as any).data) {
        payload = raw
      } else if (typeof (raw as any).reply === 'string') {
        try {
          payload = JSON.parse((raw as any).reply)
        } catch {
          payload = null
        }
      }
    }

    if (
      payload &&
      payload.action === 'SHOW_SCHEDULE_CARD' &&
      payload.data &&
      typeof payload.data.title === 'string' &&
      typeof payload.data.scheduleDate === 'string'
    ) {
      const cardData: ScheduleCardData = {
        title: payload.data.title,
        scheduleDate: payload.data.scheduleDate,
        startTime: payload.data.startTime,
        endTime: payload.data.endTime,
        status: 'pending',
      }
      addScheduleCardMessage(cardData)
    } else {
      // 普通文本消息兜底：尽量只取真正的文本部分，避免把多余调试字段一起展示给用户
      let content = ''
      if (typeof raw === 'string') {
        content = raw
      } else if (raw && typeof (raw as any).reply === 'string') {
        content = (raw as any).reply
      } else if (raw && typeof (raw as any).data === 'string') {
        content = (raw as any).data
      } else {
        content = JSON.stringify(raw)
      }
      addTextMessage('ai', content)
    }
  } catch (error) {
    // 错误提示已由统一 request 拦截器处理，这里只做兜底提示
    ElMessage.error('与 AI 助手对话失败，请稍后重试')
  } finally {
    loading.value = false
    await scrollToBottom()
  }
}

const handleConfirmSchedule = async (msg: ChatMessage) => {
  if (!msg.data) return
  if (msg.data.status === 'saved') return

  const date = msg.data.scheduleDate

  const normalizeTime = (time: string) => {
    // 将 "15:00" 或 "15:00:00" 规范为 LocalDateTime 默认可解析的格式："2026-03-05T15:00:00"
    let t = time.trim()
    if (/^\d{2}:\d{2}$/.test(t)) {
      t = `${t}:00`
    }
    return `${date}T${t}`
  }

  const payload: any = {
    title: msg.data.title,
    // ScheduleDTO 只需要 startTime 和 endTime（LocalDateTime），不再单独传 scheduleDate
    startTime: normalizeTime(msg.data.startTime),
    endTime: normalizeTime(msg.data.endTime),
    // 其余字段按后端 DTO 使用合理默认值
    content: '',
    location: '',
    reminder: 0,
  }

  try {
    await createSchedule(payload)
    msg.data.status = 'saved'
    ElMessage.success('日程创建成功')
  } catch {
    // 具体错误已由 request 拦截器提示
  }
}

const handleCancelSchedule = (msg: ChatMessage) => {
  if (!msg.data) return
  if (msg.data.status === 'saved') return
  msg.data.status = 'cancelled'
}
</script>

<style scoped>
.ai-chat-window {
  display: flex;
  flex-direction: column;
  height: 100%;
}

.chat-card {
  display: flex;
  flex-direction: column;
  height: 100%;
}

.chat-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.title {
  display: flex;
  flex-direction: column;
}

.main-title {
  font-size: 16px;
  font-weight: 600;
}

.sub-title {
  font-size: 12px;
  color: var(--el-text-color-secondary);
  margin-top: 4px;
}

.chat-body {
  flex: 1;
  min-height: 0;
}

.chat-scroll {
  height: 100%;
}

.chat-messages {
  padding: 12px 4px;
}

.chat-message-wrapper {
  margin-bottom: 12px;
}

.message-row {
  display: flex;
  align-items: flex-end;
}

.message-row-user {
  flex-direction: row-reverse;
}

.message-avatar {
  width: 32px;
  height: 32px;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  color: #fff;
  margin: 0 8px;
}

.user-avatar {
  background: var(--el-color-primary);
}

.ai-avatar {
  background: #64748b;
}

.message-bubble {
  max-width: 70%;
  border-radius: 16px;
  padding: 8px 12px;
  position: relative;
}

.user-bubble {
  background: var(--el-color-primary-light-5);
  color: var(--el-color-primary-dark-2);
}

.ai-bubble {
  background: #f3f4f6;
}

.schedule-bubble {
  padding: 4px;
  background: transparent;
}

.message-content {
  white-space: pre-wrap;
  word-break: break-word;
}

.message-meta {
  margin-top: 4px;
  text-align: right;
}

.message-meta .time {
  font-size: 11px;
  color: var(--el-text-color-secondary);
}

.loading-row {
  padding: 8px 12px;
  max-width: 60%;
}

.skeleton-bubble {
  height: 40px;
  border-radius: 16px;
}

.empty-tip {
  margin-top: 40px;
  text-align: center;
  color: var(--el-text-color-secondary);
}

.empty-tip ul {
  margin: 8px 0 0;
  padding-left: 18px;
  text-align: left;
  display: inline-block;
}

.chat-footer {
  border-top: 1px solid var(--el-border-color-lighter);
  padding-top: 8px;
  margin-top: 8px;
}

.footer-actions {
  margin-top: 8px;
  text-align: right;
}

.schedule-card {
  width: 280px;
}

.schedule-card-header .title-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 4px;
}

.schedule-card-header .label {
  font-size: 12px;
  color: var(--el-color-primary);
}

.schedule-title {
  font-size: 14px;
  font-weight: 600;
}

.schedule-card-body {
  margin-top: 8px;
}

.schedule-row {
  display: flex;
  justify-content: space-between;
  margin-bottom: 4px;
  font-size: 13px;
}

.schedule-row .label {
  color: var(--el-text-color-secondary);
}

.schedule-row .value {
  font-weight: 500;
}

.schedule-card-footer {
  margin-top: 12px;
  display: flex;
  justify-content: flex-end;
  gap: 8px;
}

.status {
  font-size: 12px;
}

.status-pending {
  color: var(--el-color-warning);
}

.status-saved {
  color: var(--el-color-success);
}

.status-cancelled {
  color: var(--el-text-color-disabled);
}
</style>

