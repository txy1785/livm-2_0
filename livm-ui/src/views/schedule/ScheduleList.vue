<template>
  <div class="schedule-page">
    <div class="schedule-header">
      <div class="header-text">
        <h1>日程日历</h1>
        <p>安排和管理你的时间</p>
      </div>
      <div class="header-actions">
        <el-radio-group v-model="viewType" size="small" class="view-toggle">
          <el-radio-button value="month">月视图</el-radio-button>
          <el-radio-button value="week">周视图</el-radio-button>
          <el-radio-button value="day">日视图</el-radio-button>
          <el-radio-button value="list">列表</el-radio-button>
        </el-radio-group>
        <el-button type="primary" class="primary-action" @click="openCreateDialog">
          新建日程
        </el-button>
      </div>
    </div>

    <!-- 列表视图 -->
    <div v-if="viewType === 'list'" class="list-card">
      <div class="list-toolbar">
        <el-form :inline="true" :model="query" class="list-form">
          <el-form-item label="标题">
            <el-input
              v-model="query.title"
              placeholder="支持模糊搜索"
              clearable
              style="width: 220px"
            />
          </el-form-item>
          <el-form-item label="日期">
            <el-date-picker
              v-model="query.scheduleDate"
              type="date"
              placeholder="选择日期"
              format="YYYY-MM-DD"
              value-format="YYYY-MM-DD"
              style="width: 200px"
            />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="handleSearch">查询</el-button>
            <el-button @click="handleReset">重置</el-button>
          </el-form-item>
        </el-form>
      </div>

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
    </div>

    <!-- 日历视图 -->
    <div v-else class="calendar-layout">
      <div v-loading="calendarLoading" class="calendar-card">
        <div class="calendar-toolbar">
          <div>
            <!-- <div class="calendar-title">日历</div> -->
            <div class="calendar-subtitle">{{ currentPeriodText }}</div>
          </div>
          <div class="calendar-nav">
            <el-button-group>
              <el-button v-if="viewType === 'week'" @click="prevPeriod">上一周</el-button>
              <el-button v-else @click="prevPeriod">
                <el-icon><ArrowLeft /></el-icon>
              </el-button>
              <el-button v-if="viewType !== 'week'" @click="goToday">今天</el-button>
              <el-button v-if="viewType === 'week'" @click="nextPeriod">下一周</el-button>
              <el-button v-else @click="nextPeriod">
                <el-icon><ArrowRight /></el-icon>
              </el-button>
            </el-button-group>
          </div>
        </div>

        <div class="calendar-container">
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
                  'selected': isMonthSelectedDate(day.date),
                  'drag-over': dragOverDay && isSameDay(day.date, dragOverDay)
                }"
                @click="handleDayClick(day.date)"
                @dragover.prevent="viewType === 'month' && handleMonthDragOver($event, day.date)"
                @drop="viewType === 'month' && handleMonthDrop($event, day.date)"
                @dragleave="viewType === 'month' && handleMonthDragLeave"
              >
                <div class="day-header-badge">
                  <!-- <span class="day-name-label">{{ day.dayName }}</span> -->
                  <span class="day-number">{{ day.day }}</span>
                </div>
                <!-- <div class="day-date-text">{{ day.dateStr }}</div> -->
                <div v-if="day.events.length" class="day-events">
                  <div
                    v-for="event in day.events.slice(0, 2)"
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
                  <div v-if="day.events.length > 2" class="event-more">...</div>
                </div>
              </div>
            </div>
          </div>

          <!-- 周视图 -->
          <div v-if="viewType === 'week'" class="week-view">
            <div class="week-header">
              <div class="week-day-grid">
                <div
                  v-for="(row, rowIndex) in weekDayRows"
                  :key="rowIndex"
                  class="week-day-row"
                >
                  <div
                    v-for="day in row"
                    :key="day.date"
                    class="week-day-pill"
                    :class="{ 'today': day.isToday, 'selected': isWeekSelectedDate(day.date) }"
                    @click="handleWeekDayClick(day.date)"
                  >
                    <div class="week-day-name">{{ day.dayName }}</div>
                    <div class="week-day-date">{{ day.dateStr }}</div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- 日视图 -->
          <div v-if="viewType === 'day'" class="day-view">
            <div class="day-header">
              <div class="day-header-spacer"></div>
              <div class="day-header-content" :class="{ 'today': currentDay.isToday }">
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
      </div>

      <div class="calendar-side-card">
        <div class="side-card-header">
          <div>
            <h3>日程</h3>
            <p class="side-card-date">{{ selectedDateText }}</p>
          </div>
        </div>
        <div class="side-card-body">
          <div v-if="!selectedDateEvents.length" class="empty-state">
            这一天没有安排事件
          </div>
          <div v-else class="event-list">
            <div
              v-for="event in selectedDateEvents"
              :key="event.id"
              class="event-card"
              @click="openEditDialog(event)"
            >
              <div class="event-card-title">
                <span>{{ event.title }}</span>
                <span v-if="event.eventType === 2" class="event-tag">待办执行</span>
              </div>
              <div class="event-card-time">
                {{ formatEventTime(event) }}
              </div>
              <div v-if="event.location" class="event-card-desc">
                {{ event.location }}
              </div>
              <button class="event-delete" @click.stop="handleDelete(event)">
                <el-icon><Delete /></el-icon>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 新建 / 编辑日程对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="''"
      width="520px"
      class="schedule-dialog"
    >
      <div class="dialog-header">
        <h3>{{ isEdit ? '编辑日程' : '添加新事件' }}</h3>
        <p>创建一个新的日程事件</p>
      </div>
      <el-form :model="form" :rules="rules" ref="formRef" label-width="90px" class="dialog-form">
        <el-form-item label="事件名称" prop="title">
          <el-input v-model="form.title" maxlength="100" placeholder="例如：团队会议" show-word-limit />
        </el-form-item>
        <el-form-item label="描述（可选）">
          <el-input
            v-model="form.content"
            type="textarea"
            :rows="3"
            maxlength="1000"
            placeholder="添加更多详情..."
            show-word-limit
          />
        </el-form-item>
        <el-form-item label="日期" prop="scheduleDate">
          <el-date-picker
            v-model="form.scheduleDate"
            type="date"
            placeholder="年 / 月 / 日"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="全天时间" class="dialog-switch">
          <el-switch v-model="form.allDay" @change="handleAllDayToggle" />
        </el-form-item>
        <div v-if="!form.allDay" class="dialog-time-row">
          <el-form-item label="开始时间" prop="startTimeOfDay">
            <el-time-picker
              v-model="form.startTimeOfDay"
              format="HH:mm"
              value-format="HH:mm"
              placeholder="--:--"
              style="width: 100%"
            />
          </el-form-item>
          <el-form-item label="结束时间" prop="endTimeOfDay">
            <el-time-picker
              v-model="form.endTimeOfDay"
              format="HH:mm"
              value-format="HH:mm"
              placeholder="--:--"
              style="width: 100%"
            />
          </el-form-item>
        </div>
        <el-form-item label="提醒" class="dialog-switch">
          <el-switch v-model="form.reminder" />
        </el-form-item>
        <el-form-item label="地点">
          <el-input v-model="form.location" maxlength="200" placeholder="请输入地点" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button class="dialog-cancel" @click="dialogVisible = false">取 消</el-button>
        <el-button class="dialog-submit" :loading="dialogLoading" @click="handleSubmit">
          保 存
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
import { ArrowLeft, ArrowRight, Delete } from '@element-plus/icons-vue'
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

const viewType = ref<'list' | 'month' | 'week' | 'day'>('month')
const currentDate = ref(new Date())
const selectedDate = ref<Date | null>(new Date())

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
  scheduleDate: '',
  allDay: false,
  startTimeOfDay: '',
  endTimeOfDay: '',
  startTime: null,
  endTime: null,
  reminder: false,
})

const rules: FormRules = {
  title: [{ required: true, message: '请输入标题', trigger: 'blur' }],
  scheduleDate: [{ required: true, message: '请选择日期', trigger: 'change' }],
}

// 星期名称
const weekdays = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日']

const getWeekdayIndex = (date: Date) => {
  const day = date.getDay()
  return day === 0 ? 6 : day - 1
}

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
  const startDay = (firstDay.getDay() + 6) % 7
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
      dayName: weekdays[getWeekdayIndex(dateObj)],
      dateStr: formatDate(dateObj),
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
      dayName: weekdays[getWeekdayIndex(dateObj)],
      dateStr: formatDate(dateObj),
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
      dayName: weekdays[getWeekdayIndex(dateObj)],
      dateStr: formatDate(dateObj),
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
      dayName: weekdays[getWeekdayIndex(date)],
      dateStr: formatDate(date),
      isToday: isSameDay(date, today),
    })
  }
  
  return days
})

const weekDayRows = computed(() => {
  return [
    weekDays.value.slice(0, 2),
    weekDays.value.slice(2, 5),
    weekDays.value.slice(5, 7),
  ]
})

const currentDay = computed(() => {
  const date = currentDate.value
  const today = new Date()
  today.setHours(0, 0, 0, 0)
  return {
    date,
    dayName: weekdays[getWeekdayIndex(date)],
    dateStr: formatDate(date),
    isToday: isSameDay(date, today),
  }
})

const selectedDateText = computed(() => {
  if (!selectedDate.value) return '选择日期查看详情'
  const date = selectedDate.value
  const weekdayText = ` ${weekdays[getWeekdayIndex(date)]}`
  return `${date.getMonth() + 1}月${date.getDate()}日${weekdayText}`
})

const selectedDateEvents = computed(() => {
  if (!selectedDate.value) return []
  return getEventsForDate(selectedDate.value)
})

const selectedDateString = computed(() => {
  if (!selectedDate.value) return ''
  return formatDate(selectedDate.value)
})

const isMonthSelectedDate = (date: Date) => {
  return !!selectedDate.value && isSameDay(selectedDate.value, date)
}

const isWeekSelectedDate = (date: Date) => {
  return !!selectedDate.value && isSameDay(selectedDate.value, date)
}

// 工具函数
function formatDate(date: Date): string {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

function formatTime(date: Date): string {
  const hours = String(date.getHours()).padStart(2, '0')
  const minutes = String(date.getMinutes()).padStart(2, '0')
  return `${hours}:${minutes}`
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
  const mondayBased = (day + 6) % 7
  const diff = d.getDate() - mondayBased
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
  const today = new Date()
  currentDate.value = today
  selectedDate.value = today
  loadCalendarData()
}

function handleDayClick(date: Date) {
  currentDate.value = date
  selectedDate.value = date
  if (viewType.value !== 'month') {
    viewType.value = 'day'
  }
  loadCalendarData()
}

function handleWeekDayClick(date: Date) {
  currentDate.value = date
  selectedDate.value = date
  loadCalendarData()
}

function handleTimeClick(date: Date, hour: number) {
  const dateTime = new Date(date)
  dateTime.setHours(hour, 0, 0, 0)
  openCreateDialog()
  form.scheduleDate = formatDate(dateTime)
  form.startTimeOfDay = `${String(hour).padStart(2, '0')}:00`
  form.endTimeOfDay = `${String((hour + 1) % 24).padStart(2, '0')}:00`
}

function buildStartDateTime(scheduleForm: any): Date | null {
  if (!scheduleForm.scheduleDate) return null
  const base = new Date(`${scheduleForm.scheduleDate}T00:00:00`)
  if (scheduleForm.allDay) {
    return base
  }
  if (!scheduleForm.startTimeOfDay) return null
  const [startHour, startMinute] = scheduleForm.startTimeOfDay.split(':').map(Number)
  base.setHours(startHour || 0, startMinute || 0, 0, 0)
  return base
}

function buildEndDateTime(scheduleForm: any): Date | null {
  if (!scheduleForm.scheduleDate) return null
  const base = new Date(`${scheduleForm.scheduleDate}T00:00:00`)
  if (scheduleForm.allDay) {
    base.setHours(23, 59, 59, 0)
    return base
  }
  if (!scheduleForm.endTimeOfDay) return null
  const [endHour, endMinute] = scheduleForm.endTimeOfDay.split(':').map(Number)
  base.setHours(endHour || 0, endMinute || 0, 0, 0)
  return base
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
    if (viewType.value === 'day' || viewType.value === 'week') {
      selectedDate.value = currentDate.value
    }
    loadCalendarData()
  }
})

watch(currentDate, (value) => {
  if (viewType.value === 'day' || viewType.value === 'week') {
    selectedDate.value = value
    return
  }
  if (!selectedDate.value) {
    selectedDate.value = value
    return
  }
  const selectedDateValue = selectedDate.value
  if (selectedDateValue.getFullYear() !== value.getFullYear() || selectedDateValue.getMonth() !== value.getMonth()) {
    selectedDate.value = value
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
    scheduleDate: selectedDateString.value || formatDate(new Date()),
    allDay: false,
    startTimeOfDay: '',
    endTimeOfDay: '',
    startTime: null,
    endTime: null,
    reminder: false,
  })
  dialogVisible.value = true
}

function handleAllDayToggle() {
  if (!form.allDay) return
  form.startTimeOfDay = ''
  form.endTimeOfDay = ''
}

watch(
  () => form.allDay,
  (value) => {
    if (!value) return
    form.startTimeOfDay = ''
    form.endTimeOfDay = ''
  },
)

function openEditDialog(row: any) {
  isEdit.value = true
  const start = row.startTime ? new Date(row.startTime) : null
  const end = row.endTime ? new Date(row.endTime) : null
  Object.assign(form, {
    id: row.id,
    title: row.title,
    content: row.content || '',
    location: row.location || '',
    scheduleDate: start ? formatDate(start) : '',
    allDay: !row.endTime,
    startTimeOfDay: start ? formatTime(start) : '',
    endTimeOfDay: end ? formatTime(end) : '',
    startTime: start,
    endTime: end,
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

    const startTime = buildStartDateTime(form)
    const endTime = buildEndDateTime(form)

    if (!startTime) {
      ElMessage.error('请选择开始时间')
      return
    }

    if (!form.allDay && !endTime) {
      ElMessage.error('请选择结束时间')
      return
    }

    // 检查时间冲突
    const conflicts = checkScheduleConflict({
      ...form,
      startTime,
      endTime: endTime || startTime,
    })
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
        startTime: formatDateTimeForApi(startTime),
        endTime: formatDateTimeForApi(endTime),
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
    const scheduleEnd = schedule.endTime ? new Date(schedule.endTime) : new Date(schedule.startTime)
    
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
  if (viewType.value !== 'list') {
    loadCalendarData()
  }
  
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
.schedule-page {
  padding: 12px 16px 16px;
  background: #fdf8f2;
  height: calc(100vh - 56px);
  color: #3f2e1c;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.schedule-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 18px;
}

.header-text h1 {
  margin: 0;
  font-size: 24px;
  font-weight: 600;
  color: #3f2e1c;
}

.header-text p {
  margin: 4px 0 0;
  font-size: 14px;
  color: #8b6f4e;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}

.view-toggle :deep(.el-radio-button__inner) {
  border-radius: 999px;
  padding: 6px 16px;
  font-weight: 500;
}

.view-toggle :deep(.el-radio-button__original-radio:checked + .el-radio-button__inner) {
  background: #d88948;
  border-color: #d88948;
}

.primary-action {
  border-radius: 999px;
  background: #d88948;
  border-color: #d88948;
}

.primary-action:hover {
  background: #c5793b;
  border-color: #c5793b;
}

.list-card {
  background: #fffaf4;
  border-radius: 18px;
  padding: 16px;
  border: 1px solid #f1e1cf;
  box-shadow: 0 10px 24px rgba(207, 171, 125, 0.12);
  flex: 1;
  min-height: 0;
  overflow: hidden;
}

.list-toolbar {
  margin-bottom: 16px;
  background: #fff2e4;
  border-radius: 14px;
  padding: 12px 16px 4px;
  border: 1px solid #f1dfc9;
}

.list-form :deep(.el-form-item__label) {
  color: #8b6f4e;
}

.pagination-bar {
  margin-top: 16px;
  display: flex;
  justify-content: flex-end;
}

.calendar-layout {
  display: grid;
  grid-template-columns: minmax(0, 2fr) minmax(260px, 1fr);
  gap: 18px;
  flex: 1;
  min-height: 0;
}

.calendar-card,
.calendar-side-card {
  background: #fffaf4;
  border-radius: 20px;
  border: 1px solid #f1e1cf;
  box-shadow: 0 10px 24px rgba(207, 171, 125, 0.12);
}

.calendar-card {
  padding: 16px 18px 20px;
  display: flex;
  flex-direction: column;
  min-height: 0;
  overflow: hidden;
}

.calendar-side-card {
  padding: 16px;
  display: flex;
  flex-direction: column;
  min-height: 0;
  overflow: hidden;
}

.calendar-toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.calendar-title {
  font-size: 18px;
  font-weight: 600;
  color: #3f2e1c;
}

.calendar-subtitle {
  margin-top: 4px;
  font-size: 13px;
  color: #b08963;
}

.calendar-nav :deep(.el-button) {
  border-radius: 999px;
}

.calendar-container {
  flex: 1;
  min-height: 0;
  overflow: hidden;
  display: flex;
  flex-direction: column;
}

.month-view {
  width: 100%;
  display: flex;
  flex-direction: column;
  flex: 1;
  min-height: 0;
}

.calendar-weekdays {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 0;
  margin-bottom: 6px;
}

.weekday {
  text-align: center;
  font-size: 13px;
  font-weight: 600;
  color: #8b6f4e;
  padding: 6px 0;
}

.calendar-grid {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 8px;
  flex: 1;
  min-height: 0;
}

.calendar-day {
  background: #fff7ee;
  border-radius: 16px;
  min-height: 78px;
  padding: 8px 10px 10px;
  cursor: pointer;
  position: relative;
  border: 1px solid transparent;
  transition: all 0.2s ease;
}

.calendar-day:hover {
  background: #fff1e2;
  transform: translateY(-1px);
}

.calendar-day.other-month {
  opacity: 0.35;
}

.calendar-day.today {
  background: #d88948;
  color: #fff;
}

.calendar-day.today .day-number,
.calendar-day.today .day-name-label,
.calendar-day.today .day-date-text {
  color: #fff;
}

.calendar-day.selected {
  background: #e7dccb;
  color: #3f2e1c;
}

.calendar-day.selected .day-number,
.calendar-day.selected .day-name-label,
.calendar-day.selected .day-date-text {
  color: #3f2e1c;
}

.calendar-day.drag-over {
  border: 2px dashed #d88948;
}

.day-header-badge {
  display: flex;
  align-items: baseline;
  gap: 6px;
  margin-bottom: 4px;
}

.day-name-label {
  font-size: 12px;
  font-weight: 600;
  color: #8b6f4e;
}

.day-number {
  font-weight: 600;
  font-size: 14px;
  color: inherit;
}

.day-date-text {
  font-size: 11px;
  color: #b08963;
  margin-bottom: 4px;
}

.day-events {
  display: flex;
  flex-direction: column;
  gap: 3px;
}

.event-item {
  font-size: 11px;
  padding: 2px 6px;
  border-radius: 999px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  cursor: pointer;
  color: #fff;
  background: #d88948;
}

.event-more {
  font-size: 11px;
  color: #b08963;
  padding-left: 6px;
}

.event-item.event-task-execution {
  background: #9c7a4c;
}

.event-item.event-conflict {
  background: #e36449;
}

.event-item.dragging {
  opacity: 0.5;
  cursor: grabbing;
}

.event-item[draggable="true"] {
  cursor: grab;
  user-select: none;
}

.week-view,
.day-view {
  width: 100%;
}

.week-header,
.day-header {
  display: flex;
  /* 水平居中 - 核心属性 */
  justify-content: center;
  /* 垂直居中 - 核心属性（如果容器有高度，文本会垂直居中） */
  align-items: center;
  /* 可选：让文本本身也居中（防止子元素是行内元素时的小偏差） */
  text-align: center;
  display: flex;
  border-radius: 16px 16px 0 0;
  background: #fff2e4;
  border: 1px solid #f1dfc9;
  overflow: hidden;
}

.week-header {
  min-height: 520px;
}

.day-header {
  min-height: 48px;
}

.week-day-grid {
  padding: 16px;
  display: flex;
  flex-direction: column;
  gap: 12px;
  flex: 1;
}

.week-day-row {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 12px;
  flex: 1;
}

.week-day-row:first-child,
.week-day-row:last-child {
  grid-template-columns: repeat(2, minmax(0, 1fr));
}

.week-day-pill {
  padding: 16px 12px;
  text-align: center;
  border-radius: 16px;
  background: #fff7ee;
  border: 1px solid #f1dfc9;
  cursor: pointer;
  transition: all 0.2s ease;
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 8px;
}

.week-day-pill:hover {
  background: #fff1e2;
}

.week-day-pill.today {
  background: #d88948;
  color: #fff;
  border-color: #d88948;
}

.week-day-pill.selected {
  background: #e7dccb;
  color: #3f2e1c;
}

.week-day-pill.today .week-day-name,
.week-day-pill.today .week-day-date {
  color: #fff;
}

.week-day-pill.selected .week-day-name,
.week-day-pill.selected .week-day-date {
  color: #3f2e1c;
}

.day-column {
  padding: 12px;
  text-align: center;
  border-left: 1px solid #f1dfc9;
}

.day-column.today {
  background: #ffe5cc;
}

.day-header-spacer {
  width: 80px;
}

.day-header-content {
  flex: 1;
  padding: 6px 12px;
  text-align: center;
  background: #fff7ee;
  border-left: 1px solid #f1dfc9;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.day-header-content.today {
  background: #ffe5cc;
}

.week-day-name,
.day-name {
  font-weight: 600;
  color: #8b6f4e;
  margin: 0;
  font-size: 14px;
}

.week-day-date,
.day-date {
  font-size: 12px;
  color: #b08963;
}

.day-body {
  display: grid;
  grid-template-columns: 80px 1fr;
  border: 1px solid #f1dfc9;
  border-top: none;
  max-height: 540px;
  overflow-y: auto;
  border-radius: 0 0 16px 16px;
}

.time-column {
  background: #fff2e4;
  border-right: 1px solid #f1dfc9;
}

.time-slot {
  height: 60px;
  padding: 8px;
  text-align: right;
  font-size: 12px;
  color: #b08963;
  border-bottom: 1px solid #f1dfc9;
}

.week-day-column,
.day-column {
  position: relative;
  border-left: 1px solid #f1dfc9;
}

.time-cell {
  height: 60px;
  border-bottom: 1px solid #f1dfc9;
  position: relative;
  cursor: pointer;
}

.time-cell:hover {
  background: #fff7ee;
}

.week-event,
.day-event {
  position: absolute;
  left: 4px;
  right: 4px;
  background: #d88948;
  color: #fff;
  padding: 4px 8px;
  border-radius: 10px;
  font-size: 12px;
  cursor: pointer;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  z-index: 1;
}

.week-event.event-task-execution,
.day-event.event-task-execution {
  background: #9c7a4c;
}

.week-event.event-conflict,
.day-event.event-conflict {
  background: #e36449;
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
  background: #fff1e2;
  border: 2px dashed #d88948;
}

.week-day-column {
  display: grid;
  grid-template-columns: 1fr;
}

.week-day-column .time-cell {
  display: grid;
  grid-template-columns: 1fr;
}

.side-card-header h3 {
  margin: 0;
  font-size: 16px;
  font-weight: 600;
  color: #3f2e1c;
}

.side-card-date {
  margin: 6px 0 0;
  font-size: 13px;
  color: #b08963;
}

.side-card-body {
  margin-top: 12px;
  flex: 1;
}

.empty-state {
  text-align: center;
  color: #b08963;
  font-size: 13px;
  padding: 40px 12px;
}

.event-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.event-card {
  background: #fff;
  border-radius: 16px;
  border: 1px solid #f1dfc9;
  padding: 12px 14px;
  cursor: pointer;
  transition: transform 0.2s ease, box-shadow 0.2s ease;
  position: relative;
}

.event-card:hover .event-delete {
  opacity: 1;
  pointer-events: auto;
}

.event-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 12px rgba(207, 171, 125, 0.18);
}

.event-card-title {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  font-weight: 600;
  color: #3f2e1c;
}

.event-tag {
  font-size: 12px;
  background: #f1dfc9;
  color: #8b6f4e;
  border-radius: 999px;
  padding: 2px 8px;
}

.event-card-time {
  margin-top: 6px;
  font-size: 12px;
  color: #8b6f4e;
}

.event-card-desc {
  margin-top: 4px;
  font-size: 12px;
  color: #b08963;
}

.event-delete {
  position: absolute;
  top: 10px;
  right: 10px;
  width: 28px;
  height: 28px;
  border-radius: 999px;
  border: none;
  background: #f7e4d6;
  color: #c0664b;
  display: flex;
  align-items: center;
  justify-content: center;
  opacity: 0;
  pointer-events: none;
  transition: opacity 0.2s ease, transform 0.2s ease;
}

.event-delete:hover {
  background: #f2d2bd;
}

.event-card:hover .event-delete {
  transform: scale(1.05);
}

.side-add {
  font-size: 12px;
  color: #d88948;
}

:deep(.schedule-dialog .el-dialog) {
  border-radius: 24px;
  background: #fdf6ee;
  box-shadow: 0 20px 40px rgba(58, 43, 25, 0.2);
}

:deep(.schedule-dialog .el-dialog__header) {
  padding: 0;
  margin: 0;
}

:deep(.schedule-dialog .el-dialog__body) {
  padding: 20px 22px 8px;
}

:deep(.schedule-dialog .el-dialog__footer) {
  padding: 0 22px 22px;
  display: flex;
  justify-content: flex-end;
  gap: 12px;
}

.dialog-header h3 {
  margin: 0 0 4px;
  font-size: 18px;
  font-weight: 600;
  color: #3f2e1c;
}

.dialog-header p {
  margin: 0 0 18px;
  font-size: 13px;
  color: #b08963;
}

.dialog-form :deep(.el-form-item) {
  margin-bottom: 14px;
}

.dialog-form :deep(.el-form-item__label) {
  color: #8b6f4e;
  font-weight: 500;
}

.dialog-form :deep(.el-input__wrapper),
.dialog-form :deep(.el-textarea__inner),
.dialog-form :deep(.el-date-editor),
.dialog-form :deep(.el-time-editor) {
  background: #fdf6ee;
  border-radius: 14px;
  border: 1px solid #e7d8c6;
  box-shadow: none;
}

.dialog-form :deep(.el-input__inner),
.dialog-form :deep(.el-textarea__inner) {
  color: #3f2e1c;
}

.dialog-form :deep(.el-input__inner::placeholder),
.dialog-form :deep(.el-textarea__inner::placeholder) {
  color: #b08963;
}

.dialog-switch :deep(.el-form-item__content) {
  display: flex;
  justify-content: flex-end;
}

.dialog-time-row {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 14px;
}

.dialog-time-row :deep(.el-form-item) {
  margin-bottom: 0;
}

:deep(.schedule-dialog .el-switch__core) {
  background: #efe0ce;
  border-color: #efe0ce;
}

:deep(.schedule-dialog .is-checked .el-switch__core) {
  background: #d88948;
  border-color: #d88948;
}

.dialog-cancel,
.dialog-submit {
  border-radius: 999px;
  padding: 6px 18px;
  font-weight: 500;
}

.dialog-cancel {
  border-color: #e7d8c6;
  color: #8b6f4e;
  background: #fdf6ee;
}

.dialog-submit {
  border-color: #d88948;
  background: #d88948;
  color: #fff;
}

.dialog-submit:hover {
  border-color: #c5793b;
  background: #c5793b;
}

@media (max-width: 1200px) {
  .calendar-layout {
    grid-template-columns: 1fr;
  }

  .calendar-side-card {
    min-height: auto;
  }
}
</style>
