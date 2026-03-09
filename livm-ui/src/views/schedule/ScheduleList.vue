<template>
  <div class="page-shell">
    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="page-header">
          <div class="left">
            <h2>日程管理</h2>
          </div>
          <div class="right">
            <el-radio-group v-model="viewType" size="small" style="margin-right: 12px">
              <el-radio-button value="list">列表</el-radio-button>
              <el-radio-button value="month">月视图</el-radio-button>
              <el-radio-button value="week">周视图</el-radio-button>
              <el-radio-button value="day">日视图</el-radio-button>
            </el-radio-group>
            <el-button type="primary" @click="openCreateDialog">
              新建日程
            </el-button>
          </div>
        </div>
        <div v-if="viewType === 'list'" class="filter-bar">
          <el-form :inline="true" :model="query">
            <el-form-item label="标题">
              <el-input
                v-model="query.title"
                placeholder="支持模糊搜索"
                clearable
                style="width: 200px"
              />
            </el-form-item>
            <el-form-item label="日期">
              <el-date-picker
                v-model="query.scheduleDate"
                type="date"
                placeholder="选择日期"
                format="YYYY-MM-DD"
                value-format="YYYY-MM-DD"
                style="width: 180px"
              />
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="handleSearch">查询</el-button>
              <el-button @click="handleReset">重置</el-button>
            </el-form-item>
          </el-form>
        </div>
        <div v-else class="calendar-header">
          <el-button-group>
            <el-button @click="prevPeriod">
              <el-icon><ArrowLeft /></el-icon>
            </el-button>
            <el-button @click="goToday">今天</el-button>
            <el-button @click="nextPeriod">
              <el-icon><ArrowRight /></el-icon>
            </el-button>
          </el-button-group>
          <span class="current-period">{{ currentPeriodText }}</span>
        </div>
      </template>

      <!-- 列表视图 -->
      <template v-if="viewType === 'list'">
        <el-table
          v-loading="loading"
          :data="tableData"
          border
          style="width: 100%"
        >
          <el-table-column prop="title" label="标题" min-width="180" show-overflow-tooltip />
          <el-table-column prop="eventType" label="类型" width="100">
            <template #default="{ row }">
              <el-tag v-if="row.eventType === 2" type="success" size="small">待办执行</el-tag>
              <el-tag v-else type="info" size="small">独立事件</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="startTime" label="开始时间" width="180">
            <template #default="{ row }">
              <span>{{ formatDateTime(row.startTime) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="endTime" label="结束时间" width="180">
            <template #default="{ row }">
              <span>{{ formatDateTime(row.endTime) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="location" label="地点" width="150" show-overflow-tooltip />
          <el-table-column prop="reminder" label="提醒" width="80">
            <template #default="{ row }">
              <el-tag :type="row.reminder ? 'success' : 'info'" size="small">
                {{ row.reminder ? '是' : '否' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="createTime" label="创建时间" width="180">
            <template #default="{ row }">
              <span>{{ formatDateTime(row.createTime) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="taskId" label="关联待办" width="120">
            <template #default="{ row }">
              <el-button
                v-if="row.taskId"
                type="primary"
                link
                size="small"
                @click.stop="openTaskFromSchedule(row)"
              >
                查看待办
              </el-button>
              <span v-else class="text-muted">无</span>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="150" fixed="right">
            <template #default="{ row }">
              <el-button type="primary" link size="small" @click="openEditDialog(row)">
                编辑
              </el-button>
              <el-button type="danger" link size="small" @click="handleDelete(row)">
                删除
              </el-button>
            </template>
          </el-table-column>
        </el-table>

        <div class="pagination-bar">
          <el-pagination
            background
            layout="prev, pager, next, jumper, ->, total"
            :current-page="pageNum"
            :page-size="pageSize"
            :total="total"
            @current-change="handlePageChange"
          />
        </div>
      </template>

      <!-- 日历视图 -->
      <template v-else>
        <div v-loading="calendarLoading" class="calendar-container">
          <!-- 月视图 -->
          <div v-if="viewType === 'month'" class="month-view">
            <div class="calendar-weekdays">
              <div class="weekday" v-for="day in weekdays" :key="day">{{ day }}</div>
            </div>
            <div class="calendar-grid">
              <div
                v-for="(day, index) in monthDays"
                :key="index"
                class="calendar-day"
                :class="{ 
                  'other-month': !day.isCurrentMonth, 
                  'today': day.isToday,
                  'drag-over': dragOverDay && isSameDay(day.date, dragOverDay)
                }"
                @click="handleDayClick(day.date)"
                @dragover.prevent="viewType === 'month' && handleMonthDragOver($event, day.date)"
                @drop="viewType === 'month' && handleMonthDrop($event, day.date)"
                @dragleave="viewType === 'month' && handleMonthDragLeave"
              >
                <div class="day-number">{{ day.day }}</div>
                <div class="day-events">
                  <div
                    v-for="event in day.events"
                    :key="event.id"
                    class="event-item"
                    :class="[getEventClass(event), { 'dragging': draggingEventId === event.id }]"
                    :draggable="viewType === 'month'"
                    @dragstart="viewType === 'month' && handleDragStart($event, event)"
                    @dragend="viewType === 'month' && handleDragEnd"
                    @click.stop="openEditDialog(event)"
                    :title="event.title"
                  >
                    {{ formatEventTime(event) }} {{ event.title }}
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- 周视图 -->
          <div v-if="viewType === 'week'" class="week-view">
            <div class="week-header">
              <div class="time-column"></div>
              <div
                v-for="day in weekDays"
                :key="day.date"
                class="week-day-header"
                :class="{ 'today': day.isToday }"
              >
                <div class="week-day-name">{{ day.dayName }}</div>
                <div class="week-day-date">{{ day.dateStr }}</div>
              </div>
            </div>
            <div class="week-body">
              <div class="time-column">
                <div v-for="hour in hours" :key="hour" class="time-slot">{{ hour }}:00</div>
              </div>
              <div
                v-for="day in weekDays"
                :key="day.date"
                class="week-day-column"
                :class="{ 'today': day.isToday }"
              >
                <div
                  v-for="hour in hours"
                  :key="hour"
                  class="time-cell"
                  :class="{ 'drag-over': dragOverTime?.date === day.date && dragOverTime?.hour === hour }"
                  @click="handleTimeClick(day.date, hour)"
                  @dragover.prevent="handleDragOver($event, day.date, hour)"
                  @drop="handleDrop($event, day.date, hour)"
                  @dragleave="handleDragLeave"
                >
                  <div
                    v-for="event in getEventsForTime(day.date, hour)"
                    :key="event.id"
                    class="week-event"
                    :class="[getEventClass(event), { 'dragging': draggingEventId === event.id }]"
                    :style="getEventStyle(event)"
                    :draggable="true"
                    @dragstart="handleDragStart($event, event)"
                    @dragend="handleDragEnd"
                    @click.stop="openEditDialog(event)"
                    :title="event.title"
                  >
                    {{ formatEventTime(event) }} {{ event.title }}
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- 日视图 -->
          <div v-if="viewType === 'day'" class="day-view">
            <div class="day-header">
              <div class="time-column"></div>
              <div class="day-column" :class="{ 'today': currentDay.isToday }">
                <div class="day-name">{{ currentDay.dayName }}</div>
                <div class="day-date">{{ currentDay.dateStr }}</div>
              </div>
            </div>
            <div class="day-body">
              <div class="time-column">
                <div v-for="hour in hours" :key="hour" class="time-slot">{{ hour }}:00</div>
              </div>
              <div class="day-column" :class="{ 'today': currentDay.isToday }">
                <div
                  v-for="hour in hours"
                  :key="hour"
                  class="time-cell"
                  :class="{ 'drag-over': dragOverTime?.date === currentDay.date && dragOverTime?.hour === hour }"
                  @click="handleTimeClick(currentDay.date, hour)"
                  @dragover.prevent="handleDragOver($event, currentDay.date, hour)"
                  @drop="handleDrop($event, currentDay.date, hour)"
                  @dragleave="handleDragLeave"
                >
                  <div
                    v-for="event in getEventsForTime(currentDay.date, hour)"
                    :key="event.id"
                    class="day-event"
                    :class="[getEventClass(event), { 'dragging': draggingEventId === event.id }]"
                    :style="getEventStyle(event)"
                    :draggable="true"
                    @dragstart="handleDragStart($event, event)"
                    @dragend="handleDragEnd"
                    @click.stop="openEditDialog(event)"
                    :title="event.title"
                  >
                    {{ formatEventTime(event) }} {{ event.title }}
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </template>
    </el-card>

    <!-- 新建 / 编辑日程对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑日程' : '新建日程'"
      width="520px"
    >
      <el-form :model="form" :rules="rules" ref="formRef" label-width="90px">
        <el-form-item label="标题" prop="title">
          <el-input v-model="form.title" maxlength="100" show-word-limit />
        </el-form-item>
        <el-form-item label="内容">
          <el-input
            v-model="form.content"
            type="textarea"
            :rows="3"
            maxlength="1000"
            show-word-limit
          />
        </el-form-item>
        <el-form-item label="地点">
          <el-input v-model="form.location" maxlength="200" />
        </el-form-item>
        <el-form-item label="开始时间" prop="startTime">
          <el-date-picker
            v-model="form.startTime"
            type="datetime"
            placeholder="选择开始时间"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="结束时间" prop="endTime">
          <el-date-picker
            v-model="form.endTime"
            type="datetime"
            placeholder="选择结束时间"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="提醒">
          <el-switch v-model="form.reminder" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取 消</el-button>
        <el-button type="primary" :loading="dialogLoading" @click="handleSubmit">
          确 定
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import { ArrowLeft, ArrowRight } from '@element-plus/icons-vue'
import {
  listSchedules,
  getScheduleById,
  createSchedule,
  updateSchedule,
  deleteSchedule,
  getSchedulesByDate,
  getSchedulesByDateRange,
} from '@/api/schedule'
import { updateTaskStatus } from '@/api/task'

const route = useRoute()
const router = useRouter()

const loading = ref(false)
const calendarLoading = ref(false)
const tableData = ref<any[]>([])
const calendarData = ref<any[]>([])
const pageNum = ref(1)
const pageSize = ref(10)
const total = ref(0)

const viewType = ref<'list' | 'month' | 'week' | 'day'>('list')
const currentDate = ref(new Date())

// 拖拽相关状态
const draggingEventId = ref<number | null>(null)
const dragOverTime = ref<{ date: Date; hour: number } | null>(null)
const dragOverDay = ref<Date | null>(null) // 月视图拖拽目标日期
const draggingEvent = ref<any | null>(null)

const query = reactive({
  title: '',
  scheduleDate: undefined as string | undefined,
})

const dialogVisible = ref(false)
const dialogLoading = ref(false)
const isEdit = ref(false)
const formRef = ref<FormInstance>()

const form = reactive<any>({
  id: null,
  title: '',
  content: '',
  location: '',
  startTime: null,
  endTime: null,
  reminder: false,
})

const rules: FormRules = {
  title: [{ required: true, message: '请输入标题', trigger: 'blur' }],
  startTime: [{ required: true, message: '请选择开始时间', trigger: 'change' }],
  endTime: [{ required: true, message: '请选择结束时间', trigger: 'change' }],
}

// 星期名称
const weekdays = ['日', '一', '二', '三', '四', '五', '六']

// 小时列表（0-23）
const hours = Array.from({ length: 24 }, (_, i) => i)

// 计算属性
const currentPeriodText = computed(() => {
  const date = currentDate.value
  if (viewType.value === 'month') {
    return `${date.getFullYear()}年${date.getMonth() + 1}月`
  } else if (viewType.value === 'week') {
    const weekStart = getWeekStart(date)
    const weekEnd = new Date(weekStart)
    weekEnd.setDate(weekEnd.getDate() + 6)
    return `${formatDate(weekStart)} - ${formatDate(weekEnd)}`
  } else {
    return formatDate(date)
  }
})

const monthDays = computed(() => {
  const date = currentDate.value
  const year = date.getFullYear()
  const month = date.getMonth()
  const firstDay = new Date(year, month, 1)
  const lastDay = new Date(year, month + 1, 0)
  const startDay = firstDay.getDay()
  const daysInMonth = lastDay.getDate()
  
  const days: any[] = []
  const today = new Date()
  today.setHours(0, 0, 0, 0)
  
  // 上个月的日期
  const prevMonth = new Date(year, month - 1, 0)
  const prevMonthDays = prevMonth.getDate()
  for (let i = startDay - 1; i >= 0; i--) {
    const day = prevMonthDays - i
    const dateObj = new Date(year, month - 1, day)
    days.push({
      date: dateObj,
      day,
      isCurrentMonth: false,
      isToday: isSameDay(dateObj, today),
      events: getEventsForDate(dateObj),
    })
  }
  
  // 当前月的日期
  for (let day = 1; day <= daysInMonth; day++) {
    const dateObj = new Date(year, month, day)
    days.push({
      date: dateObj,
      day,
      isCurrentMonth: true,
      isToday: isSameDay(dateObj, today),
      events: getEventsForDate(dateObj),
    })
  }
  
  // 下个月的日期（填满42个格子）
  const remaining = 42 - days.length
  for (let day = 1; day <= remaining; day++) {
    const dateObj = new Date(year, month + 1, day)
    days.push({
      date: dateObj,
      day,
      isCurrentMonth: false,
      isToday: isSameDay(dateObj, today),
      events: getEventsForDate(dateObj),
    })
  }
  
  return days
})

const weekDays = computed(() => {
  const weekStart = getWeekStart(currentDate.value)
  const days: any[] = []
  const today = new Date()
  today.setHours(0, 0, 0, 0)
  
  for (let i = 0; i < 7; i++) {
    const date = new Date(weekStart)
    date.setDate(date.getDate() + i)
    days.push({
      date,
      dayName: weekdays[date.getDay()],
      dateStr: formatDate(date),
      isToday: isSameDay(date, today),
    })
  }
  
  return days
})

const currentDay = computed(() => {
  const date = currentDate.value
  const today = new Date()
  today.setHours(0, 0, 0, 0)
  return {
    date,
    dayName: weekdays[date.getDay()],
    dateStr: formatDate(date),
    isToday: isSameDay(date, today),
  }
})

// 工具函数
function formatDate(date: Date): string {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

function isSameDay(date1: Date, date2: Date): boolean {
  return (
    date1.getFullYear() === date2.getFullYear() &&
    date1.getMonth() === date2.getMonth() &&
    date1.getDate() === date2.getDate()
  )
}

function getWeekStart(date: Date): Date {
  const d = new Date(date)
  const day = d.getDay()
  const diff = d.getDate() - day
  return new Date(d.setDate(diff))
}

function getEventsForDate(date: Date): any[] {
  const dateStr = formatDate(date)
  const events: any[] = []
  const seenIds = new Set<number>()
  
  for (const event of calendarData.value) {
    if (!event || !event.id) continue
    if (seenIds.has(event.id)) continue // 防止重复
    
    const eventDate = new Date(event.startTime)
    const eventDateStr = formatDate(eventDate)
    
    if (eventDateStr === dateStr) {
      events.push(event)
      seenIds.add(event.id)
    }
  }
  
  return events
}

function getEventsForTime(date: Date, hour: number): any[] {
  const dateStr = formatDate(date)
  return calendarData.value.filter((event) => {
    const eventDate = new Date(event.startTime)
    return formatDate(eventDate) === dateStr && eventDate.getHours() === hour
  })
}

function formatEventTime(event: any): string {
  const start = new Date(event.startTime)
  const end = new Date(event.endTime)
  return `${String(start.getHours()).padStart(2, '0')}:${String(start.getMinutes()).padStart(2, '0')} - ${String(end.getHours()).padStart(2, '0')}:${String(end.getMinutes()).padStart(2, '0')}`
}

function getEventClass(event: any): string {
  // 基本类型样式：独立事件 / 待办执行
  let cls = event.eventType === 2 ? 'event-task-execution' : 'event-independent'
  // 时间冲突样式叠加
  if (checkTimeConflict(event)) {
    cls += ' event-conflict'
  }
  return cls
}

function getEventStyle(event: any): any {
  const start = new Date(event.startTime)
  const end = new Date(event.endTime)
  const duration = (end.getTime() - start.getTime()) / (1000 * 60) // 分钟
  const top = (start.getMinutes() / 60) * 100 // 百分比
  const height = (duration / 60) * 100 // 百分比
  
  return {
    top: `${top}%`,
    height: `${Math.max(height, 5)}%`, // 最小高度5%
  }
}

function checkTimeConflict(event: any): boolean {
  return calendarData.value.some((other) => {
    if (other.id === event.id) return false
    const eventStart = new Date(event.startTime)
    const eventEnd = new Date(event.endTime)
    const otherStart = new Date(other.startTime)
    const otherEnd = new Date(other.endTime)
    
    return (
      (eventStart >= otherStart && eventStart < otherEnd) ||
      (eventEnd > otherStart && eventEnd <= otherEnd) ||
      (eventStart <= otherStart && eventEnd >= otherEnd)
    )
  })
}

// 日历操作
function prevPeriod() {
  const date = new Date(currentDate.value)
  if (viewType.value === 'month') {
    date.setMonth(date.getMonth() - 1)
  } else if (viewType.value === 'week') {
    date.setDate(date.getDate() - 7)
  } else {
    date.setDate(date.getDate() - 1)
  }
  currentDate.value = date
  loadCalendarData()
}

function nextPeriod() {
  const date = new Date(currentDate.value)
  if (viewType.value === 'month') {
    date.setMonth(date.getMonth() + 1)
  } else if (viewType.value === 'week') {
    date.setDate(date.getDate() + 7)
  } else {
    date.setDate(date.getDate() + 1)
  }
  currentDate.value = date
  loadCalendarData()
}

function goToday() {
  currentDate.value = new Date()
  loadCalendarData()
}

function handleDayClick(date: Date) {
  currentDate.value = date
  viewType.value = 'day'
  loadCalendarData()
}

function handleTimeClick(date: Date, hour: number) {
  const dateTime = new Date(date)
  dateTime.setHours(hour, 0, 0, 0)
  openCreateDialog()
  form.startTime = dateTime
  form.endTime = new Date(dateTime.getTime() + 60 * 60 * 1000) // 默认1小时
}

// 防抖的日历数据加载
let loadCalendarDataTimer: ReturnType<typeof setTimeout> | null = null

async function loadCalendarData() {
  if (viewType.value === 'list') return
  
  // 清除之前的定时器
  if (loadCalendarDataTimer) {
    clearTimeout(loadCalendarDataTimer)
    loadCalendarDataTimer = null
  }
  
  // 防抖处理：300ms内只执行一次
  loadCalendarDataTimer = setTimeout(async () => {
    await doLoadCalendarData()
  }, 300)
}

async function doLoadCalendarData() {
  calendarLoading.value = true
  try {
    const date = currentDate.value
    let startDate: Date
    let endDate: Date
    
    if (viewType.value === 'month') {
      startDate = new Date(date.getFullYear(), date.getMonth(), 1)
      endDate = new Date(date.getFullYear(), date.getMonth() + 1, 0)
    } else if (viewType.value === 'week') {
      startDate = getWeekStart(date)
      endDate = new Date(startDate)
      endDate.setDate(endDate.getDate() + 6)
    } else {
      startDate = new Date(date)
      endDate = new Date(date)
    }
    
    // 使用批量查询接口，一次性获取所有日程（优化性能，减少请求次数）
    const startDateStr = formatDate(startDate)
    const endDateStr = formatDate(endDate)
    const schedules = await getSchedulesByDateRange(startDateStr, endDateStr)
    
    // 去重（使用ID作为唯一标识）
    const uniqueSchedules = new Map<number, any>()
    for (const schedule of schedules) {
      if (schedule && schedule.id) {
        uniqueSchedules.set(schedule.id, schedule)
      }
    }
    calendarData.value = Array.from(uniqueSchedules.values())
  } catch (error: any) {
    ElMessage.error(error.message || '加载日程数据失败')
    calendarData.value = []
  } finally {
    calendarLoading.value = false
  }
}

async function loadData() {
  loading.value = true
  try {
    const res: any = await listSchedules(
      { pageNum: pageNum.value, pageSize: pageSize.value },
      {
        ...query,
      },
    )
    tableData.value = res?.records || []
    total.value = res?.total || 0
  } catch (error: any) {
    ElMessage.error(error.message || '加载日程列表失败')
  } finally {
    loading.value = false
  }
}

// 监听视图类型变化
watch(viewType, () => {
  if (viewType.value !== 'list') {
    loadCalendarData()
  }
})

function handleSearch() {
  pageNum.value = 1
  loadData()
}

function handleReset() {
  query.title = ''
  query.scheduleDate = undefined
  pageNum.value = 1
  loadData()
}

function handlePageChange(p: number) {
  pageNum.value = p
  loadData()
}

function openCreateDialog() {
  isEdit.value = false
  Object.assign(form, {
    id: null,
    title: '',
    content: '',
    location: '',
    startTime: null,
    endTime: null,
    reminder: false,
  })
  dialogVisible.value = true
}

function openEditDialog(row: any) {
  isEdit.value = true
  Object.assign(form, {
    id: row.id,
    title: row.title,
    content: row.content || '',
    location: row.location || '',
    startTime: row.startTime ? new Date(row.startTime) : null,
    endTime: row.endTime ? new Date(row.endTime) : null,
    reminder: row.reminder === 1 || row.reminder === true, // 后端返回的是Integer (0/1)
  })
  dialogVisible.value = true
}

// 格式化日期时间为后端期望的格式
// 创建时：后端期望 LocalDateTime 格式：yyyy-MM-ddTHH:mm:ss（不带时区）
// 更新时：后端期望 scheduleDate（yyyy-MM-dd）+ startTime/endTime（HH:mm:ss）
function formatDateTimeForApi(date: Date | string | null): string | null {
  if (!date) return null
  
  let dateObj: Date
  if (typeof date === 'string') {
    dateObj = new Date(date)
  } else if (date instanceof Date) {
    dateObj = date
  } else {
    return null
  }
  
  if (isNaN(dateObj.getTime())) {
    console.error('无效的日期:', date)
    return null
  }
  
  // 格式化为 yyyy-MM-ddTHH:mm:ss（不带时区，后端期望的 LocalDateTime 格式）
  const year = dateObj.getFullYear()
  const month = String(dateObj.getMonth() + 1).padStart(2, '0')
  const day = String(dateObj.getDate()).padStart(2, '0')
  const hours = String(dateObj.getHours()).padStart(2, '0')
  const minutes = String(dateObj.getMinutes()).padStart(2, '0')
  const seconds = String(dateObj.getSeconds()).padStart(2, '0')
  
  return `${year}-${month}-${day}T${hours}:${minutes}:${seconds}`
}

// 将日期时间拆分为日期和时间（用于更新操作）
function splitDateTime(dateTime: Date | string | null): { date: string | null; time: string | null } {
  if (!dateTime) return { date: null, time: null }
  
  let dateObj: Date
  if (typeof dateTime === 'string') {
    dateObj = new Date(dateTime)
  } else if (dateTime instanceof Date) {
    dateObj = dateTime
  } else {
    return { date: null, time: null }
  }
  
  if (isNaN(dateObj.getTime())) {
    return { date: null, time: null }
  }
  
  const year = dateObj.getFullYear()
  const month = String(dateObj.getMonth() + 1).padStart(2, '0')
  const day = String(dateObj.getDate()).padStart(2, '0')
  const hours = String(dateObj.getHours()).padStart(2, '0')
  const minutes = String(dateObj.getMinutes()).padStart(2, '0')
  const seconds = String(dateObj.getSeconds()).padStart(2, '0')
  
  return {
    date: `${year}-${month}-${day}`,
    time: `${hours}:${minutes}:${seconds}`
  }
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    
    // 检查时间冲突
    const conflicts = checkScheduleConflict(form)
    if (conflicts.length > 0 && !isEdit.value) {
      const conflictTitles = conflicts.map((c: any) => c.title).join('、')
      try {
        await ElMessageBox.confirm(
          `检测到时间冲突：${conflictTitles}。是否继续创建？`,
          '时间冲突提示',
          { type: 'warning' }
        )
      } catch {
        return // 用户取消
      }
    }
    
    dialogLoading.value = true
    try {
      // 准备提交数据
      const submitData: any = {
        title: form.title,
        content: form.content || '',
        location: form.location || '',
        startTime: formatDateTimeForApi(form.startTime),
        endTime: formatDateTimeForApi(form.endTime),
        reminder: form.reminder ? 1 : 0, // 转换为 Integer: 1-是，0-否
      }
      
      if (isEdit.value && form.id) {
        submitData.id = form.id
        await updateSchedule(submitData)
        ElMessage.success('更新成功')
      } else {
        await createSchedule(submitData)
        ElMessage.success('创建成功')
      }
      dialogVisible.value = false
      loadData()
      if (viewType.value !== 'list') {
        loadCalendarData()
      }
    } catch (error: any) {
      ElMessage.error(error.message || '保存失败')
    } finally {
      dialogLoading.value = false
    }
  })
}

function checkScheduleConflict(newSchedule: any): any[] {
  if (!newSchedule.startTime || !newSchedule.endTime) return []
  
  const newStart = new Date(newSchedule.startTime)
  const newEnd = new Date(newSchedule.endTime)
  
  const allSchedules = viewType.value === 'list' ? tableData.value : calendarData.value
  
  return allSchedules.filter((schedule: any) => {
    if (isEdit.value && schedule.id === newSchedule.id) return false
    const scheduleStart = new Date(schedule.startTime)
    const scheduleEnd = new Date(schedule.endTime)
    
    return (
      (newStart >= scheduleStart && newStart < scheduleEnd) ||
      (newEnd > scheduleStart && newEnd <= scheduleEnd) ||
      (newStart <= scheduleStart && newEnd >= scheduleEnd)
    )
  })
}

async function handleDelete(row: any) {
  try {
    await ElMessageBox.confirm(`确定要删除日程「${row.title}」吗？`, '提示', {
      type: 'warning',
    })
    await deleteSchedule(row.id)
    ElMessage.success('删除成功')
    loadData()
    if (viewType.value !== 'list') {
      loadCalendarData()
    }
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
  }
}

// 从日程跳转到关联待办
function openTaskFromSchedule(row: any) {
  if (!row.taskId) return
  router.push({ path: '/tasks', query: { taskId: row.taskId } })
}

function formatDateTime(dateTime: string) {
  if (!dateTime) return ''
  const date = new Date(dateTime)
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  const hours = String(date.getHours()).padStart(2, '0')
  const minutes = String(date.getMinutes()).padStart(2, '0')
  return `${year}-${month}-${day} ${hours}:${minutes}`
}

// 拖拽处理函数
function handleDragStart(event: DragEvent, schedule: any) {
  if (!event.dataTransfer) return
  draggingEventId.value = schedule.id
  draggingEvent.value = schedule
  event.dataTransfer.effectAllowed = 'move'
  event.dataTransfer.setData('text/plain', String(schedule.id))
  // 添加拖拽时的视觉反馈
  if (event.target instanceof HTMLElement) {
    event.target.style.opacity = '0.5'
  }
}

function handleDragEnd(event: DragEvent) {
  draggingEventId.value = null
  draggingEvent.value = null
  dragOverTime.value = null
  // 恢复视觉反馈
  if (event.target instanceof HTMLElement) {
    event.target.style.opacity = '1'
  }
}

function handleDragOver(event: DragEvent, date: Date, hour: number) {
  if (!draggingEvent.value) return
  dragOverTime.value = { date, hour }
  if (event.dataTransfer) {
    event.dataTransfer.dropEffect = 'move'
  }
}

function handleDragLeave() {
  // 延迟清除，避免快速移动时闪烁
  setTimeout(() => {
    if (!document.querySelector('.time-cell:hover')) {
      dragOverTime.value = null
    }
  }, 100)
}

async function handleDrop(event: DragEvent, targetDate: Date, targetHour: number) {
  event.preventDefault()
  if (!draggingEvent.value) return

  const schedule = draggingEvent.value
  
  // 验证 schedule 数据
  if (!schedule.id || !schedule.startTime || !schedule.endTime) {
    ElMessage.error('日程数据不完整，无法更新')
    draggingEventId.value = null
    draggingEvent.value = null
    dragOverTime.value = null
    return
  }

  try {
    const oldStartTime = new Date(schedule.startTime)
    const oldEndTime = new Date(schedule.endTime)
    
    // 验证时间有效性
    if (isNaN(oldStartTime.getTime()) || isNaN(oldEndTime.getTime())) {
      ElMessage.error('原始时间格式错误')
      return
    }
    
    const duration = oldEndTime.getTime() - oldStartTime.getTime()
    if (duration <= 0) {
      ElMessage.error('日程时长无效')
      return
    }

    // 计算新的开始时间
    const newStartTime = new Date(targetDate)
    newStartTime.setHours(targetHour, 0, 0, 0)

    // 计算新的结束时间（保持原有时长）
    const newEndTime = new Date(newStartTime.getTime() + duration)

    // 验证新时间有效性
    if (isNaN(newStartTime.getTime()) || isNaN(newEndTime.getTime())) {
      ElMessage.error('新时间格式错误')
      return
    }

    // 将日期时间拆分为日期和时间（后端更新DTO需要分开的格式）
    const startDateTime = splitDateTime(newStartTime)
    const endDateTime = splitDateTime(newEndTime)

    // 准备更新数据，后端期望 scheduleDate + startTime/endTime（LocalTime格式）
    const updateData: any = {
      id: schedule.id,
      title: schedule.title || '',
      content: schedule.content || '',
      location: schedule.location || '',
      scheduleDate: startDateTime.date, // 日期部分
      startTime: startDateTime.time, // 时间部分（HH:mm:ss）
      endTime: endDateTime.time, // 时间部分（HH:mm:ss）
      reminder: (schedule.reminder === 1 || schedule.reminder === true) ? 1 : 0, // 确保转换为 Integer
    }

    // 检查必需字段
    if (!updateData.scheduleDate || !updateData.startTime || !updateData.endTime) {
      ElMessage.error('时间格式错误，无法更新')
      return
    }

    // 调试日志（开发环境）
    if (import.meta.env.DEV) {
      console.log('拖拽更新数据:', updateData)
    }

    // 更新日程
    await updateSchedule(updateData)

    ElMessage.success('日程时间已更新')
    
    // 延迟刷新日历数据，避免立即触发多次请求
    setTimeout(() => {
      loadCalendarData()
    }, 200)
  } catch (error: any) {
    console.error('拖拽更新失败:', error)
    // 显示更详细的错误信息
    const errorMsg = error.response?.data?.message || error.message || '更新失败'
    ElMessage.error(`更新失败：${errorMsg}`)
  } finally {
    draggingEventId.value = null
    draggingEvent.value = null
    dragOverTime.value = null
  }
}

// 月视图拖拽处理
function handleMonthDragOver(event: DragEvent, date: Date) {
  if (!draggingEvent.value) return
  dragOverDay.value = date
  if (event.dataTransfer) {
    event.dataTransfer.dropEffect = 'move'
  }
}

function handleMonthDragLeave() {
  setTimeout(() => {
    if (!document.querySelector('.calendar-day:hover')) {
      dragOverDay.value = null
    }
  }, 100)
}

async function handleMonthDrop(event: DragEvent, targetDate: Date) {
  event.preventDefault()
  if (!draggingEvent.value) return

  const schedule = draggingEvent.value
  
  // 验证 schedule 数据
  if (!schedule.id || !schedule.startTime || !schedule.endTime) {
    ElMessage.error('日程数据不完整，无法更新')
    draggingEventId.value = null
    draggingEvent.value = null
    dragOverDay.value = null
    return
  }

  try {
    const oldStartTime = new Date(schedule.startTime)
    const oldEndTime = new Date(schedule.endTime)
    
    // 验证时间有效性
    if (isNaN(oldStartTime.getTime()) || isNaN(oldEndTime.getTime())) {
      ElMessage.error('原始时间格式错误')
      return
    }
    
    const duration = oldEndTime.getTime() - oldStartTime.getTime()
    if (duration <= 0) {
      ElMessage.error('日程时长无效')
      return
    }

    // 保持原有时段，只改变日期
    const newStartTime = new Date(targetDate)
    newStartTime.setHours(oldStartTime.getHours(), oldStartTime.getMinutes(), 0, 0)

    const newEndTime = new Date(newStartTime.getTime() + duration)

    // 验证新时间有效性
    if (isNaN(newStartTime.getTime()) || isNaN(newEndTime.getTime())) {
      ElMessage.error('新时间格式错误')
      return
    }

    // 将日期时间拆分为日期和时间（后端更新DTO需要分开的格式）
    const startDateTime = splitDateTime(newStartTime)
    const endDateTime = splitDateTime(newEndTime)

    // 准备更新数据，后端期望 scheduleDate + startTime/endTime（LocalTime格式）
    const updateData: any = {
      id: schedule.id,
      title: schedule.title || '',
      content: schedule.content || '',
      location: schedule.location || '',
      scheduleDate: startDateTime.date, // 日期部分
      startTime: startDateTime.time, // 时间部分（HH:mm:ss）
      endTime: endDateTime.time, // 时间部分（HH:mm:ss）
      reminder: (schedule.reminder === 1 || schedule.reminder === true) ? 1 : 0, // 确保转换为 Integer
    }

    // 检查必需字段
    if (!updateData.scheduleDate || !updateData.startTime || !updateData.endTime) {
      ElMessage.error('时间格式错误，无法更新')
      return
    }

    // 调试日志（开发环境）
    if (import.meta.env.DEV) {
      console.log('拖拽更新数据:', updateData)
    }

    await updateSchedule(updateData)

    ElMessage.success('日程日期已更新')
    
    // 延迟刷新日历数据，避免立即触发多次请求
    setTimeout(() => {
      loadCalendarData()
    }, 200)
  } catch (error: any) {
    console.error('拖拽更新失败:', error)
    // 显示更详细的错误信息
    const errorMsg = error.response?.data?.message || error.message || '更新失败'
    ElMessage.error(`更新失败：${errorMsg}`)
  } finally {
    draggingEventId.value = null
    draggingEvent.value = null
    dragOverDay.value = null
  }
}

onMounted(async () => {
  loadData()
  
  // 检查是否有scheduleId参数，如果有则自动打开编辑对话框
  const scheduleId = route.query.scheduleId
  if (scheduleId) {
    const id = typeof scheduleId === 'string' ? parseInt(scheduleId) : Number(scheduleId)
    if (!isNaN(id)) {
      try {
        const schedule = await getScheduleById(id)
        openEditDialog(schedule)
      } catch (error: any) {
        ElMessage.error(error.message || '加载日程失败')
      }
    }
  }
})
</script>

<style scoped>
.page-shell { padding: 4px; }
.panel-card { border-radius: 14px; border: 1px solid #e5e7eb; }
.page-header { display: flex; justify-content: space-between; align-items: center; }
.page-header h2 { margin: 0; font-size: 22px; color: #0f172a; }

.filter-bar {
  margin-top: 16px;
  padding: 14px 14px 0;
  border-radius: 12px;
  background: #f8fafc;
  border: 1px solid #e5e7eb;
}

.calendar-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-top: 12px;
}

.current-period {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.pagination-bar {
  margin-top: 16px;
  display: flex;
  justify-content: flex-end;
}

/* 日历视图样式 */
.calendar-container {
  min-height: 500px;
}

/* 月视图 */
.month-view {
  width: 100%;
}

.calendar-weekdays {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 1px;
  background: #e4e7ed;
  border: 1px solid #e4e7ed;
}

.weekday {
  background: #f5f7fa;
  padding: 12px;
  text-align: center;
  font-weight: 600;
  color: #606266;
}

.calendar-grid {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 1px;
  background: #e4e7ed;
  border: 1px solid #e4e7ed;
  border-top: none;
}

.calendar-day {
  background: #fff;
  min-height: 120px;
  padding: 8px;
  cursor: pointer;
  transition: background 0.2s;
}

.calendar-day:hover {
  background: #f5f7fa;
}

.calendar-day.other-month {
  background: #fafafa;
  color: #c0c4cc;
}

.calendar-day.today {
  background: #ecf5ff;
}

.calendar-day.today .day-number {
  background: #409eff;
  color: #fff;
  border-radius: 50%;
  width: 24px;
  height: 24px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

.day-number {
  font-weight: 600;
  margin-bottom: 4px;
}

.day-events {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.event-item {
  font-size: 12px;
  padding: 2px 4px;
  background: #409eff;
  color: #fff;
  border-radius: 2px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  cursor: pointer;
}

.event-item.event-independent {
  background: #409eff;
}

.event-item.event-task-execution {
  background: #67c23a;
}

.event-item.event-conflict {
  background: #f56c6c;
}

.event-item.dragging {
  opacity: 0.5;
  cursor: grabbing;
}

.event-item[draggable="true"] {
  cursor: grab;
  user-select: none;
}

.calendar-day.drag-over {
  background: #ecf5ff;
  border: 2px dashed #409eff;
}

/* 周视图和日视图 */
.week-view,
.day-view {
  width: 100%;
}

.week-header,
.day-header {
  display: grid;
  grid-template-columns: 80px 1fr;
  border: 1px solid #e4e7ed;
  background: #f5f7fa;
}

.week-day-header,
.day-column {
  padding: 12px;
  text-align: center;
  border-left: 1px solid #e4e7ed;
}

.week-day-header.today,
.day-column.today {
  background: #ecf5ff;
}

.week-day-name,
.day-name {
  font-weight: 600;
  color: #606266;
  margin-bottom: 4px;
}

.week-day-date,
.day-date {
  font-size: 14px;
  color: #909399;
}

.week-body,
.day-body {
  display: grid;
  grid-template-columns: 80px 1fr;
  border: 1px solid #e4e7ed;
  border-top: none;
  max-height: 600px;
  overflow-y: auto;
}

.time-column {
  background: #f5f7fa;
  border-right: 1px solid #e4e7ed;
}

.time-slot {
  height: 60px;
  padding: 8px;
  text-align: right;
  font-size: 12px;
  color: #909399;
  border-bottom: 1px solid #e4e7ed;
}

.week-day-column,
.day-column {
  position: relative;
  border-left: 1px solid #e4e7ed;
}

.week-day-column.today,
.day-column.today {
  background: #fafcff;
}

.time-cell {
  height: 60px;
  border-bottom: 1px solid #e4e7ed;
  position: relative;
  cursor: pointer;
}

.time-cell:hover {
  background: #f5f7fa;
}

.week-event,
.day-event {
  position: absolute;
  left: 2px;
  right: 2px;
  background: #409eff;
  color: #fff;
  padding: 4px 8px;
  border-radius: 4px;
  font-size: 12px;
  cursor: pointer;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  z-index: 1;
}

.week-event.event-independent,
.day-event.event-independent {
  background: #409eff;
}

.week-event.event-task-execution,
.day-event.event-task-execution {
  background: #67c23a;
}

.week-event.event-conflict,
.day-event.event-conflict {
  background: #f56c6c;
}

.week-event.dragging,
.day-event.dragging {
  opacity: 0.5;
  cursor: grabbing;
}

.week-event,
.day-event {
  cursor: grab;
  user-select: none;
}

.week-event:active,
.day-event:active {
  cursor: grabbing;
}

.time-cell.drag-over {
  background: #ecf5ff;
  border: 2px dashed #409eff;
}

.week-day-column {
  display: grid;
  grid-template-columns: 1fr;
}

.week-day-column .time-cell {
  display: grid;
  grid-template-columns: 1fr;
}
</style>
