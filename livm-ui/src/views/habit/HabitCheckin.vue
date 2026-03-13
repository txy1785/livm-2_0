<template>
  <div class="habit-checkin-page">
    <div class="page-header">
      <div>
        <h2>习惯追踪</h2>
        <p>养成好习惯，每天进步一点点</p>
      </div>
      <div class="header-actions">
        <el-button class="stats-btn" @click="toggleStats">
          图形化统计
        </el-button>
        <el-button type="primary" class="add-btn" @click="handleAddHabit">
          <el-icon><Plus /></el-icon>
          添加习惯
        </el-button>
      </div>
    </div>

    <transition name="stats-fade">
      <div v-show="showStats" class="habit-stats">
        <el-card shadow="never" class="stats-card">
          <div ref="statsChartRef" class="stats-chart"></div>
        </el-card>
      </div>
    </transition>

    <div class="habit-list" v-loading="loading">
      <el-card
        v-for="habit in habits"
        :key="habit.id"
        shadow="never"
        class="habit-card"
        @click="openHabitDetail(habit)"
      >
        <div class="habit-card-menu">
          <el-icon class="menu-delete" @click.stop="handleDeleteHabit(habit)">
            <Delete />
          </el-icon>
          <span class="menu-more" @click.stop="openEditDialog(habit)">···</span>
        </div>
        <div class="habit-card-header">
          <div class="habit-title">
            <span class="habit-dot"></span>
            <div>
              <div class="habit-name">{{ habit.title }}</div>
              <div class="habit-desc">{{ habit.description }}</div>
              <div class="habit-meta">
                <span class="meta-item">累计次数：{{ habit.totalCount ?? 0 }}次</span>
                <span v-if="habit.habitType === 1" class="meta-item">累计时长：{{ habit.totalMinutes ?? 0 }}分钟</span>
              </div>
            </div>
          </div>
        </div>
      </el-card>
    </div>

    <el-dialog
      v-model="detailDialogVisible"
      width="480px"
      class="habit-detail-dialog"
      :show-close="false"
      :close-on-click-modal="true"
      align-center
    >
      <div class="detail-timer" v-if="detailHabit?.habitType === 1">
        <div class="timer-habit-name">{{ detailHabit?.title }}</div>
        <div class="timer-main">
          <div class="timer-countdown">{{ formatTimer(timerSeconds) }}</div>
          <div class="timer-actions">
            <el-tooltip :content="timerRunning ? `剩余${Math.max(0, 2 - pauseCount)}次暂停` : '开始专注'" placement="bottom">
              <el-button class="icon-action" circle @click="handleDetailCheckin">
                <el-icon>
                  <VideoPause v-if="timerRunning" />
                  <CaretRight v-else />
                </el-icon>
              </el-button>
            </el-tooltip>
          </div>
        </div>
        <div class="timer-title">{{ timerTitle }}</div>
        <div v-if="pauseSeconds > 0" class="timer-pause">
          {{ formatTimer(pauseSeconds) }}
        </div>
      </div>
    </el-dialog>

    <el-dialog v-model="countDialogVisible" width="320px" class="habit-count-dialog" align-center>
      <div class="count-dialog-content">
        <div class="count-dialog-title">确认打卡</div>
        <div class="count-dialog-desc">{{ countHabit?.title }}</div>
      </div>
      <template #footer>
        <div class="count-dialog-footer">
          <el-button @click="countDialogVisible = false">取消</el-button>
          <el-button type="primary" :loading="countLoading" @click="confirmCountCheckin">确认</el-button>
        </div>
      </template>
    </el-dialog>

    <el-dialog v-model="addDialogVisible" title="添加习惯" width="420px">
      <el-form :model="addForm" label-width="80px">
        <el-form-item label="名称">
          <el-input v-model="addForm.name" placeholder="例如：每日阅读" maxlength="20" />
        </el-form-item>
        <el-form-item label="类型">
          <el-radio-group v-model="addForm.habitType">
            <el-radio :value="2">次数打卡</el-radio>
            <el-radio :value="1">时长打卡</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item v-if="addForm.habitType === 1" label="时长">
          <el-select
            v-model="addForm.targetValue"
            style="width: 180px"
            filterable
            allow-create
            default-first-option
            placeholder="选择或输入分钟数"
          >
            <el-option :value="15" label="15 分钟" />
            <el-option :value="30" label="30 分钟" />
            <el-option :value="45" label="45 分钟" />
            <el-option :value="60" label="60 分钟" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="addDialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="addLoading" @click="submitAddHabit">确定</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="editDialogVisible" title="编辑习惯" width="420px" class="habit-edit-dialog">
      <div class="timer-dialog">
        <div class="timer-title">本次计时长度</div>
        <el-select v-model="editForm.targetValue" style="width: 180px">
          <el-option :value="15" label="15 分钟" />
          <el-option :value="30" label="30 分钟" />
          <el-option :value="45" label="45 分钟" />
          <el-option :value="60" label="60 分钟" />
        </el-select>
        <div class="timer-tip">用于调整该习惯默认时长</div>
      </div>
      <template #footer>
        <el-button @click="editDialogVisible = false">关闭</el-button>
        <el-button type="primary" :loading="editLoading" @click="saveEditHabit">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { Plus, Delete, CaretRight, VideoPause, CircleCheck } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import * as echarts from 'echarts'
import {
  createHabit,
  createHabitCheckin,
  deleteHabit,
  deleteHabitCheckin,
  getHabitOverview,
  getHabitStats,
  listHabitCheckinDates,
  updateHabit,
} from '@/api/habit'

defineOptions({ name: 'HabitCheckin' })

type HabitItem = {
  id: number
  title: string
  description: string
  habitType?: number
  targetValue?: number
  unit?: string
  totalCount?: number
  totalMinutes?: number
  checkedDates: string[]
}

type WeekDay = {
  label: string
  day: number
  date: string
}

type HabitCheckinMap = Record<number, Record<string, number>>

type HabitCreateForm = {
  name: string
  habitType: number
  targetValue?: number
  unit?: string
}

type HabitDetail = {
  title: string
  description: string
  habitType?: number
  targetValue?: number
}

const habits = ref<HabitItem[]>([])
const weekDays = ref<WeekDay[]>([])
const loading = ref(false)
const checkinIdMap = ref<HabitCheckinMap>({})

const addDialogVisible = ref(false)
const addLoading = ref(false)
const addForm = ref({
  name: '',
  habitType: 2,
  targetValue: 30,
})

const detailDialogVisible = ref(false)
const detailHabit = ref<HabitItem | null>(null)

const countDialogVisible = ref(false)
const countLoading = ref(false)
const countHabit = ref<HabitItem | null>(null)

const showStats = ref(false)
const statsChartRef = ref<HTMLDivElement | null>(null)
let statsChart: echarts.ECharts | null = null

watch(statsChartRef, async (el) => {
  if (el && showStats.value) {
    await nextTick()
    renderStatsChart()
  }
})

const editDialogVisible = ref(false)
const editLoading = ref(false)
const editForm = ref({
  id: 0,
  habitType: 2,
  targetValue: 30,
})

const timerRunning = ref(false)
const timerDuration = ref(30)
const timerSeconds = ref(0)
const timerHabit = ref<HabitItem | null>(null)
const timerDay = ref<WeekDay | null>(null)
const pauseCount = ref(0)
const pauseSeconds = ref(0)
let timerInterval: ReturnType<typeof setInterval> | null = null
let pauseInterval: ReturnType<typeof setInterval> | null = null

const weekDaysComputed = computed(() => weekDays.value)

const timerTitle = computed(() => {
  if (pauseSeconds.value > 0) {
    return '暂停中'
  }
  if (timerRunning.value) {
    return '开始专注'
  }
  return '专注倒计时'
})

const statsData = ref({
  labels: [] as string[],
  dates: [] as string[],
  focusMinutes: [] as number[],
  checkinCounts: [] as number[],
})

async function toggleStats() {
  showStats.value = !showStats.value
  if (showStats.value) {
    await loadStats()
    await nextTick()
    renderStatsChart()
  }
}

async function loadStats() {
  try {
    const res = await getHabitStats()
    statsData.value = {
      labels: res?.labels ?? [],
      dates: res?.dates ?? [],
      focusMinutes: res?.focusMinutes ?? [],
      checkinCounts: res?.checkinCounts ?? [],
    }
  } catch (error: any) {
    ElMessage.error(error?.message || '统计数据加载失败')
  }
}

function getStatsOption() {
  return {
    tooltip: { trigger: 'axis' },
    legend: { show: false },
    grid: { left: '6%', right: '6%', top: '10%', bottom: '8%', containLabel: true },
    xAxis: {
      type: 'category',
      data: statsData.value.labels,
      axisTick: { show: false },
      axisLine: { lineStyle: { color: '#e5e7eb' } },
      axisLabel: { color: '#94a3b8' },
    },
    yAxis: {
      type: 'value',
      axisLine: { show: false },
      splitLine: { lineStyle: { color: '#f1f5f9' } },
      axisLabel: { color: '#94a3b8' },
    },
    series: [
      {
        name: '今天累计专注',
        type: 'bar',
        barWidth: 16,
        data: statsData.value.focusMinutes,
        itemStyle: { color: '#f59e0b' },
      },
      {
        name: '今日累计打卡',
        type: 'line',
        smooth: true,
        data: statsData.value.checkinCounts,
        itemStyle: { color: '#16a34a' },
      },
    ],
  }
}

function renderStatsChart() {
  if (!statsChartRef.value) return
  if (!statsChart) {
    statsChart = echarts.init(statsChartRef.value)
  }
  statsChart.setOption(getStatsOption(), true)
  statsChart.resize()
}

function handleStatsResize() {
  statsChart?.resize()
}

watch([showStats, statsData], async ([visible]) => {
  if (visible) {
    await nextTick()
    renderStatsChart()
  }
})

async function loadOverview() {
  loading.value = true
  try {
    const res = await getHabitOverview()
    habits.value = res?.habits ?? []
    weekDays.value = res?.weekDays ?? []
    await loadCheckinIds()
  } catch (error: any) {
    ElMessage.error(error?.message || '加载习惯追踪失败')
  } finally {
    loading.value = false
  }
}

async function loadCheckinIds() {
  if (!weekDays.value.length || !habits.value.length) {
    checkinIdMap.value = {}
    return
  }

  const startDate = weekDays.value[0].date
  const endDate = weekDays.value[weekDays.value.length - 1].date
  const map: HabitCheckinMap = {}

  await Promise.all(
    habits.value.map(async (habit) => {
      try {
        const dates = await listHabitCheckinDates({
          habitId: habit.id,
          startDate,
          endDate,
        })
        map[habit.id] = {}
        dates.forEach((item) => {
          map[habit.id][item.date] = item.id
        })
      } catch (error: any) {
        map[habit.id] = {}
      }
    }),
  )

  checkinIdMap.value = map
}

function handleAddHabit() {
  addForm.value = { name: '', habitType: 2, targetValue: 30 }
  addDialogVisible.value = true
}

async function submitAddHabit() {
  if (!addForm.value.name) {
    ElMessage.warning('请输入习惯名称')
    return
  }
  addLoading.value = true
  try {
    const payload: HabitCreateForm = {
      name: addForm.value.name,
      habitType: addForm.value.habitType,
      targetValue: addForm.value.habitType === 1 ? addForm.value.targetValue : undefined,
      unit: addForm.value.habitType === 1 ? '分钟' : undefined,
    }
    await createHabit(payload)
    ElMessage.success('添加成功')
    addDialogVisible.value = false
    await loadOverview()
  } catch (error: any) {
    ElMessage.error(error?.message || '添加失败')
  } finally {
    addLoading.value = false
  }
}

async function handleDeleteHabit(habit: HabitItem) {
  try {
    await ElMessageBox.confirm('确认删除该习惯？', '提示', { type: 'warning' })
    await deleteHabit(habit.id)
    ElMessage.success('删除成功')
    await loadOverview()
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error?.message || '删除失败')
    }
  }
}

function openHabitDetail(habit: HabitItem) {
  detailHabit.value = habit
  if (habit.habitType !== 1) {
    countHabit.value = habit
    countDialogVisible.value = true
    return
  }
  detailDialogVisible.value = true
}

async function confirmCountCheckin() {
  if (!countHabit.value || !weekDays.value.length) return
  countLoading.value = true
  try {
    const today = weekDays.value[weekDays.value.length - 1]
    await createCheckin(countHabit.value, today)
    countDialogVisible.value = false
  } catch (error: any) {
    ElMessage.error(error?.message || '打卡失败')
  } finally {
    countLoading.value = false
  }
}

function openEditDialog(habit: HabitItem) {
  editForm.value = {
    id: habit.id,
    habitType: habit.habitType ?? 2,
    targetValue: habit.targetValue ?? 30,
  }
  editDialogVisible.value = true
}

async function saveEditHabit() {
  if (!editForm.value.id) {
    ElMessage.warning('未获取到习惯ID')
    return
  }
  editLoading.value = true
  try {
    await updateHabit(editForm.value.id, {
      habitType: editForm.value.habitType,
      targetValue: editForm.value.habitType === 1 ? editForm.value.targetValue : undefined,
      unit: editForm.value.habitType === 1 ? '分钟' : undefined,
    })
    ElMessage.success('保存成功')
    editDialogVisible.value = false
    await loadOverview()
  } catch (error: any) {
    ElMessage.error(error?.message || '保存失败')
  } finally {
    editLoading.value = false
  }
}

async function handleDetailCheckin() {
  if (!detailHabit.value) return
  const today = weekDays.value[weekDays.value.length - 1]
  if (detailHabit.value.habitType !== 1) {
    await createCheckin(detailHabit.value, today)
    detailDialogVisible.value = false
    return
  }
  timerHabit.value = detailHabit.value
  timerDay.value = today
  if (!timerRunning.value && timerSeconds.value === 0) {
    timerDuration.value = detailHabit.value.targetValue || 30
    timerSeconds.value = timerDuration.value * 60
  }
  if (timerRunning.value) {
    pauseTimer()
  } else {
    startCountdown()
  }
}

async function toggleCheckin(habit: HabitItem, day: WeekDay) {
  const hasChecked = habit.checkedDates.includes(day.date)
  if (hasChecked) {
    await cancelCheckin(habit, day)
  } else {
    await createCheckin(habit, day)
  }
}

async function createCheckin(habit: HabitItem, day: WeekDay) {
  try {
    const id = await createHabitCheckin({ habitId: habit.id, checkinDate: day.date })
    habit.checkedDates = Array.from(new Set([...habit.checkedDates, day.date]))
    if (!checkinIdMap.value[habit.id]) {
      checkinIdMap.value[habit.id] = {}
    }
    checkinIdMap.value[habit.id][day.date] = id
    ElMessage.success('已打卡')
  } catch (error: any) {
    ElMessage.error(error?.message || '打卡失败')
  }
}

async function cancelCheckin(habit: HabitItem, day: WeekDay) {
  const checkinId = checkinIdMap.value?.[habit.id]?.[day.date]
  if (!checkinId) {
    ElMessage.warning('无法找到打卡记录')
    return
  }

  try {
    await deleteHabitCheckin(checkinId)
    habit.checkedDates = habit.checkedDates.filter((date) => date !== day.date)
    delete checkinIdMap.value[habit.id][day.date]
    ElMessage.success('已取消')
  } catch (error: any) {
    ElMessage.error(error?.message || '取消失败')
  }
}

function startTimerCheckin(habit: HabitItem, day: WeekDay) {
  timerHabit.value = habit
  timerDay.value = day
  timerDuration.value = habit.targetValue || 30
  timerSeconds.value = timerDuration.value * 60
  pauseCount.value = 0
  pauseSeconds.value = 0
}

function formatTimer(seconds: number) {
  const m = Math.floor(seconds / 60)
  const s = seconds % 60
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
}

function clearTimerInterval() {
  if (timerInterval) {
    clearInterval(timerInterval)
    timerInterval = null
  }
}

function clearPauseInterval() {
  if (pauseInterval) {
    clearInterval(pauseInterval)
    pauseInterval = null
  }
}

function startCountdown() {
  clearTimerInterval()
  clearPauseInterval()
  pauseSeconds.value = 0
  timerRunning.value = true
  timerInterval = setInterval(() => {
    if (timerSeconds.value > 0) {
      timerSeconds.value -= 1
      return
    }
    clearTimerInterval()
    timerRunning.value = false
    finishTimerCheckin()
  }, 1000)
}

function startPauseCountdown() {
  clearPauseInterval()
  pauseSeconds.value = 5 * 60
  pauseInterval = setInterval(() => {
    if (pauseSeconds.value > 0) {
      pauseSeconds.value -= 1
      return
    }
    clearPauseInterval()
    resumeTimer()
  }, 1000)
}

function pauseTimer() {
  if (pauseCount.value >= 2) {
    ElMessage.warning('本次计时最多暂停 2 次')
    return
  }
  pauseCount.value += 1
  timerRunning.value = false
  clearTimerInterval()
  startPauseCountdown()
}

function resumeTimer() {
  clearPauseInterval()
  startCountdown()
}

async function finishTimerCheckin() {
  if (!timerHabit.value || !timerDay.value) {
    return
  }
  try {
    const id = await createHabitCheckin({
      habitId: timerHabit.value.id,
      checkinDate: timerDay.value.date,
      duration: timerDuration.value,
    })
    if (!timerHabit.value.checkedDates.includes(timerDay.value.date)) {
      timerHabit.value.checkedDates.push(timerDay.value.date)
    }
    if (!checkinIdMap.value[timerHabit.value.id]) {
      checkinIdMap.value[timerHabit.value.id] = {}
    }
    checkinIdMap.value[timerHabit.value.id][timerDay.value.date] = id
    ElMessage.success('已累计本次计时')
  } catch (error: any) {
    ElMessage.error(error?.message || '计时打卡失败')
  } finally {
    clearTimerInterval()
    clearPauseInterval()
    timerRunning.value = false
  }
}

function stopTimer() {
  timerRunning.value = false
  clearTimerInterval()
  clearPauseInterval()
  timerSeconds.value = 0
  pauseSeconds.value = 0
  pauseCount.value = 0
}

onMounted(() => {
  loadOverview()
  window.addEventListener('resize', handleStatsResize)
  // TODO 离开/刷新页面后倒计时继续
})

onUnmounted(() => {
  window.removeEventListener('resize', handleStatsResize)
  statsChart?.dispose()
  statsChart = null
})
</script>

<style scoped>
.habit-checkin-page {
  display: flex;
  flex-direction: column;
  gap: 20px;
  padding: 12px;
}

.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  flex-wrap: wrap;
}

.page-header h2 {
  margin: 0;
  font-size: 22px;
  font-weight: 600;
  color: #0f172a;
}

.page-header p {
  margin: 6px 0 0;
  color: #9c8e7d;
  font-size: 14px;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}

.stats-btn {
  border-radius: 20px;
  padding: 8px 16px;
  border: 1px solid #e2e8f0;
  color: #475569;
  background: #ffffff;
  font-weight: 600;
}

.stats-btn:hover {
  border-color: #93c5fd;
  color: #2563eb;
  background: #eff6ff;
}

.add-btn {
  border-radius: 20px;
  padding: 8px 16px;
  font-weight: 600;
  background: rgb(245, 158, 11);
  border-color: rgb(245, 158, 11);
  color: #ffffff;
}

.add-btn:hover,
.add-btn:focus {
  background: rgb(236, 148, 8);
  border-color: rgb(236, 148, 8);
  color: #ffffff;
}

.habit-stats {
  display: flex;
  flex-direction: column;
  gap: 16px;
  will-change: opacity;
}

.habit-list {
  transition: opacity 0.2s ease;
}

.stats-card {
  border-radius: 18px;
  border: 1px solid #eadfce;
  background: #fffaf3;
}

.stats-chart {
  width: 100%;
  height: 320px;
}

.stats-fade-enter-active,
.stats-fade-leave-active {
  transition: opacity 0.25s ease;
}

.stats-fade-enter-from,
.stats-fade-leave-to {
  opacity: 0;
}

.stats-fade-enter-to,
.stats-fade-leave-from {
  opacity: 1;
}

.habit-list {
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.habit-card {
  border-radius: 18px;
  border: 1px solid #eadfce;
  background: #fffaf3;
  cursor: pointer;
  position: relative;
}

.habit-card:hover {
  border-color: #f2c68a;
  box-shadow: 0 8px 20px rgba(206, 166, 111, 0.16);
}

.habit-card-menu {
  position: absolute;
  right: 18px;
  bottom: 16px;
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 18px;
  color: #b59d86;
  user-select: none;
}

.menu-delete,
.menu-more {
  cursor: pointer;
}

.menu-delete:hover,
.menu-more:hover {
  color: #8b6b43;
}

.menu-btn {
  display: none;
}

.habit-card :deep(.el-card__body) {
  padding: 20px 22px;
}

.habit-card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}

.habit-title {
  display: flex;
  align-items: center;
  gap: 12px;
}

.habit-dot {
  width: 10px;
  height: 10px;
  border-radius: 999px;
  background: #f59e0b;
}

.habit-name {
  font-size: 16px;
  font-weight: 600;
  color: #1f2937;
}

.habit-desc {
  margin-top: 4px;
  font-size: 13px;
  color: #9c8e7d;
}

.habit-meta {
  margin-top: 6px;
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
  font-size: 12px;
  color: #7a6f60;
}

.habit-meta .meta-item {
  padding: 2px 8px;
  background: #fff4e5;
  border-radius: 999px;
}

.icon-btn {
  border: none;
  background: transparent;
  color: #c0a58a;
}

.icon-btn:hover {
  color: #e28a37;
  background: #fff1e6;
}

.habit-detail-dialog :deep(.el-dialog) {
  border-radius: 22px;
  background: rgba(183, 200, 188, 0.6);
  backdrop-filter: blur(14px);
  -webkit-backdrop-filter: blur(14px);
  border: 1px solid rgba(171, 190, 176, 0.6);
  overflow: hidden;
  box-shadow: 0 24px 60px rgba(15, 23, 42, 0.22);
}

.habit-detail-dialog :deep(.el-dialog__header) {
  display: none;
}

.habit-detail-dialog :deep(.el-dialog__body) {
  padding: 0;
}

.habit-detail-dialog :deep(.el-overlay) {
  backdrop-filter: blur(6px);
}

.habit-count-dialog :deep(.el-dialog) {
  border-radius: 18px;
  background: #ffffff;
  box-shadow: 0 16px 30px rgba(31, 41, 55, 0.18);
}

.habit-count-dialog :deep(.el-dialog__header) {
  display: none;
}

.habit-count-dialog :deep(.el-dialog__body) {
  padding: 24px 24px 12px;
}

:deep(.habit-count-dialog .el-dialog__footer) {
  padding: 0 24px 20px;
}

:deep(.habit-count-dialog .el-dialog__footer .el-button) {
  border-radius: 16px;
}

:deep(.habit-count-dialog .el-dialog__footer .el-button--primary) {
  background: rgb(245, 158, 11);
  border-color: rgb(245, 158, 11);
}

:deep(.habit-count-dialog .el-dialog__footer .el-button--primary:hover) {
  background: rgb(236, 148, 8);
  border-color: rgb(236, 148, 8);
}

.count-dialog-content {
  display: flex;
  flex-direction: column;
  gap: 8px;
  align-items: center;
}

.count-dialog-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
}

.count-dialog-title {
  font-size: 16px;
  font-weight: 600;
  color: #1f2937;
}

.count-dialog-desc {
  font-size: 14px;
  color: #94a3b8;
}

.detail-content {
  display: flex;
  flex-direction: column;
  gap: 14px;
  color: #334155;
}

.detail-timer {
  padding: 22px 24px;
  border-radius: 22px;
  background: #ffffff;
  box-shadow: none;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 10px;
}

.timer-main {
  display: grid;
  grid-template-columns: 1fr auto 1fr;
  align-items: center;
  width: 100%;
}

.timer-actions {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  grid-column: 3;
}

.icon-action {
  width: 52px;
  height: 52px;
  border-radius: 16px;
  border: none;
  background: rgba(255, 255, 255, 0.85);
  color: #2f6b5f;
  box-shadow: 0 10px 24px rgba(47, 107, 95, 0.18);
}

.icon-action:hover {
  background: rgba(255, 255, 255, 0.95);
  color: #1f4f46;
}

.timer-countdown {
  font-size: 40px;
  font-weight: 700;
  letter-spacing: 2px;
  color: #1f2937;
  font-family: "Square", "Microsoft YaHei", "PingFang SC", sans-serif;
  justify-self: center;
  grid-column: 2;
}

.timer-title {
  font-size: 13px;
  color: #9aa4a0;
  letter-spacing: 2px;
  font-family: "Square", "Microsoft YaHei", "PingFang SC", sans-serif;
}

.timer-habit-name {
  font-size: 14px;
  color: #64748b;
  font-weight: 600;
  letter-spacing: 1px;
  font-family: "Square", "Microsoft YaHei", "PingFang SC", sans-serif;
}

.timer-pause {
  font-size: 13px;
  color: #7f8c85;
  font-family: "Square", "Microsoft YaHei", "PingFang SC", sans-serif;
}

.habit-week {
  margin-top: 18px;
  display: grid;
  grid-template-columns: repeat(7, minmax(0, 1fr));
  gap: 12px;
  align-items: center;
  text-align: center;
}

.day-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: #8b7b6a;
}

.day-circle {
  width: 34px;
  height: 34px;
  border-radius: 999px;
  border: 2px solid #e6d9c8;
  background: #fff8ef;
}

.day-circle.active {
  border-color: #f59e0b;
  background: #f9d395;
}

.day-date {
  font-size: 12px;
  color: #a18f7b;
}

@media (max-width: 900px) {
  .habit-week {
    grid-template-columns: repeat(4, minmax(0, 1fr));
  }
}

@media (max-width: 600px) {
  .habit-week {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}
</style>
