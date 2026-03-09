<template>
  <div class="ai-chat-window">
    <div class="chat-shell">
      <!-- 轻量提示（抽屉本身已有标题，这里只保留一句说明） -->
      <div class="chat-top-hint">
        聊一聊，帮你快速创建日程、记录收支
      </div>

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

              <!-- AI 文本消息（支持 Markdown 渲染） -->
              <!-- 需求：AI 不需要头像区域、不需要聊天气泡，内容更靠左、占用更大宽度 -->
              <div v-else-if="msg.from === 'ai' && msg.type === 'text'" class="message-row message-row-ai">
                <div class="ai-content">
                  <div class="message-content ai-markdown-content">
                    <template v-if="msg.streaming">
                      <div class="ai-streaming-plain">{{ msg.content || '' }}</div>
                    </template>
                    <template v-else>
                      <!-- 使用 v-md-editor 的预览模式渲染 Markdown -->
                      <v-md-editor
                        :model-value="msg.content || ''"
                        mode="preview"
                        class="ai-markdown-viewer"
                      />
                    </template>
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
                <!-- 需求：AI 不需要头像区域、不需要聊天气泡 -->
                <div class="ai-content">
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

              <!-- AI 财务记录确认卡片 -->
              <div
                v-else-if="msg.from === 'ai' && msg.type === 'finance-record-card' && msg.financeData"
                class="message-row message-row-ai"
              >
                <!-- 需求：AI 不需要头像区域、不需要聊天气泡 -->
                <div class="ai-content">
                  <el-card class="finance-card" shadow="always">
                    <div class="finance-card-header">
                      <div class="title-row">
                        <span class="label">财务记录草稿</span>
                        <span class="status" :class="`status-${msg.financeData.status || 'pending'}`">
                          {{
                            msg.financeData.status === 'saved'
                              ? '已保存'
                              : msg.financeData.status === 'cancelled'
                                ? '已取消'
                                : '待确认'
                          }}
                        </span>
                      </div>
                      <div class="finance-type" :class="msg.financeData.recordType === 1 ? 'type-income' : 'type-expense'">
                        {{ msg.financeData.recordType === 1 ? '收入' : '支出' }}
                      </div>
                    </div>
                    <div class="finance-card-body">
                      <div class="finance-row amount-row">
                        <span class="label">金额</span>
                        <span class="value" :class="msg.financeData.recordType === 1 ? 'amount-income' : 'amount-expense'">
                          ¥{{ formatAmount(msg.financeData.amount) }}
                        </span>
                      </div>
                      <div class="finance-row">
                        <span class="label">日期</span>
                        <span class="value">{{ msg.financeData.recordDate }}</span>
                      </div>
          <!-- 需求：创建账单时必须提供“账户信息”给用户选择，并优先显示默认账户 -->
          <div class="finance-row">
            <span class="label">账户</span>
            <div class="value">
              <el-select
                v-model="msg.financeData.accountId"
                filterable
                placeholder="请选择账户"
                style="width: 220px"
                :loading="accountLoading"
                @visible-change="handleAccountSelectVisible"
                @change="() => msg.financeData && syncFinanceAccountName(msg.financeData)"
              >
                <el-option
                  v-for="acc in accountList"
                  :key="acc.id"
                  :label="`${acc.accountName}${acc.isDefault === 1 ? '（默认）' : ''}  ·  ¥${formatAmount(acc.balance)}`"
                  :value="acc.id"
                />
              </el-select>
            </div>
          </div>
                      <div v-if="msg.financeData.categoryName" class="finance-row">
                        <span class="label">分类</span>
                        <span class="value">{{ msg.financeData.categoryName }}</span>
                      </div>
                      <div v-if="msg.financeData.remark" class="finance-row">
                        <span class="label">备注</span>
                        <span class="value">{{ msg.financeData.remark }}</span>
                      </div>
                    </div>
                    <div class="finance-card-footer">
                      <el-button
                        type="primary"
                        size="small"
                        :disabled="msg.financeData.status === 'saved' || msg.financeData.status === 'cancelled'"
                        @click="handleConfirmFinanceRecord(msg)"
                      >
                        确认并保存
                      </el-button>
                      <el-button
                        size="small"
                        :disabled="msg.financeData.status === 'saved' || msg.financeData.status === 'cancelled'"
                        @click="handleCancelFinanceRecord(msg)"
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
                <li>「我今天午饭花了10块钱」</li>
                <li>「收到工资5000元，存入工资卡」</li>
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
          placeholder="和 LIVM 助手聊一聊，例如：帮我创建一个明天下午三点到四点的健身计划，或：我今天午饭花了10块钱"
          @keydown.enter.exact.prevent="handleSend"
        />
        <div class="footer-actions">
          <el-button type="primary" :loading="loading" @click="handleSend">
            发送
          </el-button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, nextTick } from 'vue'
import { ElMessage } from 'element-plus'
// NOTE: 这里使用相对路径，避免某些环境下 @/ 别名未被 linter 正确解析
import { chatWithAiStream } from '../api/ai'
import { createSchedule } from '../api/schedule'
import { createRecord } from '../api/finance/record'
import { listAccounts } from '../api/finance/account'
import type { FinanceAccount } from '../api/finance/account'

type MessageFrom = 'user' | 'ai'
type MessageType = 'text' | 'schedule-card' | 'finance-record-card'
type ScheduleStatus = 'pending' | 'saved' | 'cancelled'
type FinanceRecordStatus = 'pending' | 'saved' | 'cancelled'

interface ScheduleCardData {
  title: string
  scheduleDate: string
  startTime: string
  endTime: string
  status?: ScheduleStatus
}

interface FinanceRecordCardData {
  recordType: number  // 1-收入，2-支出
  amount: number
  recordDate: string
  accountId: number | null
  categoryId: number | null
  remark?: string
  accountName?: string  // 前端显示用
  categoryName?: string  // 前端显示用
  status?: FinanceRecordStatus
}

interface ChatMessage {
  id: string
  from: MessageFrom
  type: MessageType
  time: string
  content?: string
  streaming?: boolean
  data?: ScheduleCardData
  financeData?: FinanceRecordCardData
}

const messages = reactive<ChatMessage[]>([])
const inputText = ref('')
const loading = ref(false)
const scrollbarRef = ref()
const sessionId = ref<string | undefined>(undefined)

// 财务：账户列表（用于 AI 账单草稿的“账户选择”）
const accountList = ref<FinanceAccount[]>([])
const accountLoading = ref(false)

async function ensureAccountListLoaded() {
  if (accountLoading.value) return
  if (accountList.value.length > 0) return
  accountLoading.value = true
  try {
    const list = await listAccounts()
    // 优先显示默认账户，其次按 sort / createTime 的后端排序结果（这里做一个稳定兜底排序）
    accountList.value = (list || []).slice().sort((a: FinanceAccount, b: FinanceAccount) => {
      const ad = a.isDefault === 1 ? 1 : 0
      const bd = b.isDefault === 1 ? 1 : 0
      if (ad !== bd) return bd - ad
      return (a.sort ?? 0) - (b.sort ?? 0)
    })
  } catch {
    // 具体错误已由 request 拦截器处理，这里静默即可
  } finally {
    accountLoading.value = false
  }
}

// 用函数承接模板事件，避免在模板里出现 any / TS 类型标注导致的 lint/解析问题
function handleAccountSelectVisible(visible: boolean) {
  if (visible) {
    ensureAccountListLoaded()
  }
}

function getDefaultAccountId(): number | null {
  const def = accountList.value.find((a: FinanceAccount) => a.isDefault === 1)
  return def ? def.id : (accountList.value[0]?.id ?? null)
}

function syncFinanceAccountName(data: FinanceRecordCardData) {
  if (!data.accountId) {
    data.accountName = ''
    return
  }
  const acc = accountList.value.find((a: FinanceAccount) => a.id === data.accountId)
  data.accountName = acc?.accountName || ''
}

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

const addTextMessage = (from: MessageFrom, content: string, streaming = false): ChatMessage => {
  const msg: ChatMessage = {
    id: `${Date.now()}-${Math.random().toString(36).slice(2)}`,
    from,
    type: 'text',
    content,
    streaming,
    time: formatTime(),
  }
  messages.push(msg)
  // 返回数组中的响应式对象，避免后续流式更新改到 raw 对象导致界面不刷新
  return messages[messages.length - 1] as ChatMessage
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

const addFinanceRecordCardMessage = (data: FinanceRecordCardData) => {
  messages.push({
    id: `${Date.now()}-${Math.random().toString(36).slice(2)}`,
    from: 'ai',
    type: 'finance-record-card',
    financeData: data,
    time: formatTime(),
  })
}

const formatAmount = (amount: number | string): string => {
  const num = typeof amount === 'string' ? parseFloat(amount) : amount
  return num.toFixed(2)
}

/**
 * 从可能包含 Markdown 代码块的文本中提取纯 JSON 字符串。
 * 大模型可能将工具返回的 JSON 包裹在 ```json ... ``` 或 ``` ... ``` 中。
 */
function extractJsonFromContent(content: string): string {
  if (!content || typeof content !== 'string') return ''
  const trimmed = content.trim()
  // 匹配 ```json ... ``` 或 ``` ... ```
  const codeBlockMatch = trimmed.match(/^```(?:json)?\s*([\s\S]*?)\s*```\s*$/m)
  const extracted = codeBlockMatch?.[1]
  if (extracted != null) return extracted.trim()
  return trimmed
}

/**
 * 归一化 Markdown 表格：
 * - 修复“表头+分隔线”和“数据行”之间插入空行导致表格被拆成两张表的问题。
 */
function normalizeMarkdownTables(content: string): string {
  if (!content || typeof content !== 'string') return content
  let out = content

  // 统一换行符：CRLF/CR -> LF
  out = out.replace(/\r\n/g, '\n').replace(/\r/g, '\n')

  // 还原被转义的换行
  if (!out.includes('\n') && out.includes('\\n')) {
    out = out.replace(/\\r\\n/g, '\n').replace(/\\n/g, '\n').replace(/\\r/g, '\n')
  }

  // 清理“仅含空白”的空行
  out = out.replace(/^[ \t]+$/gm, '')

  // 先压缩多余空行（普通段落最多保留一空行）
  out = out.replace(/\n{3,}/g, '\n\n')

  // 表格前后与内部尽量不保留空行，避免 markdown 把表格拆段
  out = out.replace(/\n\n(?=\s*\|)/g, '\n')
  out = out.replace(/(?<=\|[^\n]*\|)\n\n/g, '\n')

  // 表头与分隔线之间、分隔线与数据行之间不允许空行
  out = out.replace(/(\|[^\n]*\|)\n\s*\n(\|[ \t:\-|\u00A0]+\|)/g, '$1\n$2')
  out = out.replace(/(\|[ \t:\-|\u00A0]+\|)\n\s*\n(\|[^\n]*\|)/g, '$1\n$2')

  // 如果模型把两行表格粘到一行（...| | ...|），拆回独立行
  out = out.replace(/\|\s*(\|\s*[📅💰✅🗓️📘💡\u4e00-\u9fa5A-Za-z0-9])/g, '|\n| $1')

  // 列表项若被粘连（"比如：- xxx- yyy"），补回换行
  out = out.replace(/([：:])\s*(-\s*"?)/g, '$1\n$2')
  out = out.replace(/"\s*-(?=\s*"?)/g, '"\n-')

  // 正文段落保留单空行（段落分隔）
  out = out.replace(/\n\n+/g, '\n\n')

  return out.replace(/^\s+|\s+$/g, '')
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
    if (!sessionId.value) {
      sessionId.value = `${Date.now()}-${Math.random().toString(36).slice(2)}`
    }

    const aiMsg = addTextMessage('ai', '', true)

    let gotFirstChunk = false
    await chatWithAiStream(
      { message: text, sessionId: sessionId.value },
      (chunk: string) => {
        if (!gotFirstChunk) {
          gotFirstChunk = true
          // 一旦收到首个分片，立即结束发送按钮 loading，避免后端连接未及时关闭造成一直转圈
          loading.value = false
        }
        aiMsg.content = (aiMsg.content || '') + chunk
        scrollToBottom()
      },
    )

    const rawContent = aiMsg.content || ''
    let content = normalizeMarkdownTables(rawContent)
    // 防止流式分片中空行/控制字符影响 Markdown 渲染
    content = content.replace(/\u0000/g, '')

    // 调试：对比“流式原文”和“最终渲染前文本”，定位段落空行来源
    // 可在浏览器控制台搜索 [AI_STREAM_DEBUG]
    console.groupCollapsed('[AI_STREAM_DEBUG] content compare')
    console.log('[AI_STREAM_DEBUG] raw length:', rawContent.length)
    console.log('[AI_STREAM_DEBUG] normalized length:', content.length)
    console.log('[AI_STREAM_DEBUG] raw text:\n', rawContent)
    console.log('[AI_STREAM_DEBUG] normalized text:\n', content)
    console.log(
      '[AI_STREAM_DEBUG] raw visible newline:',
      rawContent.replace(/\n/g, '\\n\n').replace(/\r/g, '\\r')
    )
    console.log(
      '[AI_STREAM_DEBUG] normalized visible newline:',
      content.replace(/\n/g, '\\n\n').replace(/\r/g, '\\r')
    )
    console.groupEnd()

    aiMsg.content = content
    aiMsg.streaming = false

    // 流结束后再判断是否是工具卡片 JSON
    let payload: any = null
    try {
      const jsonStr = extractJsonFromContent(content)
      payload = jsonStr ? JSON.parse(jsonStr) : null
    } catch {
      payload = null
    }

    // 处理日程卡片
    if (
      payload &&
      payload.action === 'SHOW_SCHEDULE_CARD' &&
      payload.data &&
      typeof payload.data.title === 'string' &&
      typeof payload.data.scheduleDate === 'string'
    ) {
      messages.splice(messages.indexOf(aiMsg), 1)
      const cardData: ScheduleCardData = {
        title: payload.data.title,
        scheduleDate: payload.data.scheduleDate,
        startTime: payload.data.startTime,
        endTime: payload.data.endTime,
        status: 'pending',
      }
      addScheduleCardMessage(cardData)
    }
    // 处理财务记录卡片
    else if (
      payload &&
      payload.action === 'SHOW_FINANCE_RECORD_CARD' &&
      payload.data &&
      typeof payload.data.recordType === 'number' &&
      payload.data.amount !== undefined &&
      typeof payload.data.recordDate === 'string'
    ) {
      messages.splice(messages.indexOf(aiMsg), 1)
      // 确保账户列表已加载（用于默认账户选择 & 下拉展示）
      await ensureAccountListLoaded()

      const cardData: FinanceRecordCardData = {
        recordType: payload.data.recordType,
        amount: typeof payload.data.amount === 'string' ? parseFloat(payload.data.amount) : payload.data.amount,
        recordDate: payload.data.recordDate,
        // 账户选择：优先使用 AI 解析的 accountId，否则回退到“默认账户”
        accountId: payload.data.accountId || getDefaultAccountId(),
        categoryId: payload.data.categoryId || null,
        remark: payload.data.remark || '',
        status: 'pending',
      }
      syncFinanceAccountName(cardData)
      addFinanceRecordCardMessage(cardData)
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

const handleConfirmFinanceRecord = async (msg: ChatMessage) => {
  if (!msg.financeData) return
  if (msg.financeData.status === 'saved') return

  if (!msg.financeData.accountId) {
    ElMessage.warning('账户信息缺失，无法保存')
    return
  }

  const payload: any = {
    recordType: msg.financeData.recordType,
    amount: msg.financeData.amount,
    recordDate: msg.financeData.recordDate,
    accountId: msg.financeData.accountId,
  }
  
  // 只有存在时才添加可选字段
  if (msg.financeData.categoryId) {
    payload.categoryId = msg.financeData.categoryId
  }
  if (msg.financeData.remark) {
    payload.remark = msg.financeData.remark
  }

  try {
    await createRecord(payload)
    msg.financeData.status = 'saved'
    ElMessage.success('财务记录创建成功')
  } catch {
    // 具体错误已由 request 拦截器提示
  }
}

const handleCancelFinanceRecord = (msg: ChatMessage) => {
  if (!msg.financeData) return
  if (msg.financeData.status === 'saved') return
  msg.financeData.status = 'cancelled'
}
</script>

<style scoped>
.ai-chat-window {
  display: flex;
  flex-direction: column;
  height: 100%;
  background: #ffffff;
}

/* =========================
 * 可手动微调的样式参数（你后续想微调就改这里）
 * - AI 字号：--ai-font-size
 * - AI 流式行距：--ai-stream-line-height
 * - AI 渲染后行距：--ai-markdown-line-height
 * - AI 内容最大宽度：--ai-max-width
 * - 用户气泡最大宽度：--user-bubble-max-width
 * ========================= */
.ai-chat-window {
  --ai-font-size: 12px;               /* ✅ 调小字体：12~14px 都可以 */
  --ai-stream-line-height: 1.75;       /* ✅ 流式输出阶段行距 */
  --ai-markdown-line-height: 1.42;      /* ✅ 渲染后 Markdown 行距（明显更紧凑） */
  --ai-markdown-paragraph-gap: 0.06em;  /* ✅ 渲染后段落间距（最小化） */
  --ai-max-width: 100%;               /* ✅ AI 内容占弹窗比例：80%~100% */
  --user-bubble-max-width: 70%;
}

.chat-shell {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 0;
}

.chat-top-hint {
  padding: 10px 16px;
  font-size: 12px;
  color: var(--el-text-color-secondary);
  border-bottom: 1px solid var(--el-border-color-lighter);
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(10px);
}

.chat-body {
  flex: 1;
  min-height: 0;
}

.chat-scroll {
  height: 100%;
}

.chat-messages {
  padding: 14px 12px;
  background: #ffffff;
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

.message-row-ai {
  /* AI 回复不需要头像区域，内容靠左 */
  justify-content: flex-start;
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
  max-width: var(--user-bubble-max-width);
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
  /* AI 回复通常包含表格/长文本，适当放宽气泡宽度 */
  max-width: 100%;
}

/* AI 回复内容块（无气泡/无头像） */
.ai-content {
  width: var(--ai-max-width);
  padding: 2px 0;
}

.message-content {
  white-space: pre-wrap;
  word-break: break-word;
}

.ai-streaming-plain {
  font-size: var(--ai-font-size);
  line-height: var(--ai-stream-line-height);
  white-space: pre-wrap;
  word-break: break-word;
}

/* AI Markdown 输出样式优化 */
.ai-markdown-content {
  max-width: 100%;
  overflow-x: auto;
}

.ai-markdown-viewer {
  padding: 0;
}

.ai-markdown-viewer :deep(.v-md-editor) {
  background-color: transparent;
  box-shadow: none;
  border: none;
}

.ai-markdown-viewer :deep(.v-md-editor__toolbar) {
  display: none;
}

.ai-markdown-viewer :deep(.v-md-editor__main) {
  padding: 0;
}

.ai-markdown-viewer :deep(.github-markdown-body),
.ai-markdown-viewer :deep(.v-md-editor-preview) {
  background-color: transparent;
  font-size: var(--ai-font-size);
  line-height: var(--ai-markdown-line-height);
  word-break: normal;
}

/* 兼容不同 markdown 主题容器，强制压缩段落/列表间距 */
.ai-markdown-viewer :deep(.github-markdown-body p),
.ai-markdown-viewer :deep(.github-markdown-body ul),
.ai-markdown-viewer :deep(.github-markdown-body ol),
.ai-markdown-viewer :deep(.github-markdown-body blockquote),
.ai-markdown-viewer :deep(.v-md-editor-preview p),
.ai-markdown-viewer :deep(.v-md-editor-preview ul),
.ai-markdown-viewer :deep(.v-md-editor-preview ol),
.ai-markdown-viewer :deep(.v-md-editor-preview blockquote) {
  margin-top: 0 !important;
  margin-bottom: var(--ai-markdown-paragraph-gap) !important;
}

.ai-markdown-viewer :deep(.github-markdown-body ul),
.ai-markdown-viewer :deep(.github-markdown-body ol),
.ai-markdown-viewer :deep(.v-md-editor-preview ul),
.ai-markdown-viewer :deep(.v-md-editor-preview ol) {
  padding-left: 1.1em !important;
}

.ai-markdown-viewer :deep(.github-markdown-body li),
.ai-markdown-viewer :deep(.v-md-editor-preview li) {
  margin: 0 !important;
}

.ai-markdown-viewer :deep(.github-markdown-body li + li),
.ai-markdown-viewer :deep(.v-md-editor-preview li + li) {
  margin-top: 0 !important;
}

.ai-markdown-viewer :deep(table) {
  width: 100%;
  border-collapse: collapse;
  table-layout: auto;
}

.ai-markdown-viewer :deep(th),
.ai-markdown-viewer :deep(td) {
  border: 1px solid #ebeef5;
  padding: 8px 10px;
  vertical-align: top;
  white-space: normal;
  word-break: break-word;
  overflow-wrap: anywhere;
}

.ai-markdown-viewer :deep(th) {
  background: #f5f7fa;
  font-weight: 600;
}

.ai-markdown-viewer :deep(tr:nth-child(even) td) {
  background: #fafafa;
}

.ai-markdown-viewer :deep(code) {
  background-color: #f5f7fa;
  padding: 2px 4px;
  border-radius: 3px;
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
  padding: 12px 12px 14px;
  margin-top: 0;
  background: #ffffff;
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

.finance-card {
  width: 300px;
}

.finance-card-header .title-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 4px;
}

.finance-card-header .label {
  font-size: 12px;
  color: var(--el-color-primary);
}

.finance-type {
  font-size: 14px;
  font-weight: 600;
  margin-top: 4px;
}

.type-income {
  color: var(--el-color-success);
}

.type-expense {
  color: var(--el-color-danger);
}

.finance-card-body {
  margin-top: 8px;
}

.finance-row {
  display: flex;
  justify-content: space-between;
  margin-bottom: 6px;
  font-size: 13px;
}

.amount-row {
  margin-bottom: 8px;
  padding-bottom: 6px;
  border-bottom: 1px solid var(--el-border-color-lighter);
}

.finance-row .label {
  color: var(--el-text-color-secondary);
}

.finance-row .value {
  font-weight: 500;
}

.amount-income {
  color: var(--el-color-success);
  font-size: 16px;
  font-weight: 600;
}

.amount-expense {
  color: var(--el-color-danger);
  font-size: 16px;
  font-weight: 600;
}

.finance-card-footer {
  margin-top: 12px;
  display: flex;
  justify-content: flex-end;
  gap: 8px;
}
</style>

