<template>
  <div class="today-overview">
    <el-card shadow="never" class="overview-card" v-loading="loading">
      <template #header>
        <div class="card-header">
          <span class="title">
            <el-icon><Clock /></el-icon>
            今日概览
          </span>
          <el-button text @click="goToTodayTasks">
            查看全部
            <el-icon><ArrowRight /></el-icon>
          </el-button>
        </div>
      </template>

      <el-tabs v-model="activeTab" class="overview-tabs">
        <el-tab-pane name="tasks">
          <template #label>
            <span class="tab-label">
              <el-icon><List /></el-icon>
              今日待办
              <el-badge v-if="(overview?.statistics?.totalTasks || 0) > 0" :value="overview?.statistics?.totalTasks || 0" :max="99" class="tab-badge" />
            </span>
          </template>

          <div v-if="(overview?.todayTasks?.length || 0) === 0" class="empty-block">
            <el-empty description="今日暂无待办" :image-size="80" />
          </div>
          <div v-else class="task-items">
            <div
              v-for="task in overview?.todayTasks || []"
              :key="task.id"
              class="task-item"
              :class="{ overdue: task.overdue }"
            >
              <el-checkbox
                :model-value="task.status === 2"
                @change="val => val && handleCompleteTask(task.id)"
              />
              <div class="task-content" @click="openTaskDetail(task.id)">
                <div class="task-title">
                  <span class="name">{{ task.taskName }}</span>
                  <el-tag v-if="task.hasSchedule" size="small" type="success">
                    <el-icon><Clock /></el-icon>
                    已安排时间
                  </el-tag>
                </div>
                <div class="task-meta">
                  <el-tag :type="getPriorityType(task.priority)" size="small">
                    {{ task.priorityName || '普通' }}
                  </el-tag>
                  <span class="deadline">
                    截止：{{ formatDeadline(task.deadline) }}
                  </span>
                </div>
              </div>
              <el-button
                v-if="!task.hasSchedule && task.status !== 2"
                type="primary"
                link
                size="small"
                @click="openArrangeDialog(task)"
              >
                安排时间
              </el-button>
            </div>
          </div>
        </el-tab-pane>

        <el-tab-pane name="schedules">
          <template #label>
            <span class="tab-label">
              <el-icon><Calendar /></el-icon>
              今日日程
              <el-badge v-if="(overview?.statistics?.totalSchedules || 0) > 0" :value="overview?.statistics?.totalSchedules || 0" :max="99" class="tab-badge" />
            </span>
          </template>

          <div v-if="(overview?.todaySchedules?.length || 0) === 0" class="empty-block">
            <el-empty description="今日日程为空" :image-size="80" />
          </div>
          <div v-else class="schedule-items">
            <div
              v-for="s in overview?.todaySchedules || []"
              :key="s.id"
              class="schedule-item"
              @click="openScheduleDetail(s.id)"
            >
              <div class="time">{{ formatTimeRange(s.startTime, s.endTime) }}</div>
              <div class="title">
                <span>{{ s.title }}</span>
              </div>
              <div class="meta">
                <el-tag v-if="s.eventType === 2" type="success" size="small">待办执行</el-tag>
                <el-tag v-else type="info" size="small">独立事件</el-tag>
              </div>
            </div>
          </div>
        </el-tab-pane>

        <el-tab-pane name="overdue">
          <template #label>
            <span class="tab-label">
              <el-icon><Warning /></el-icon>
              已逾期
              <el-badge
                v-if="(overview?.statistics?.overdueCount || 0) > 0"
                :value="overview?.statistics?.overdueCount || 0"
                :max="99"
                type="danger"
                class="tab-badge"
              />
            </span>
          </template>

          <div v-if="(overview?.overdueTasks?.length || 0) === 0" class="empty-block">
            <el-empty description="暂无逾期待办" :image-size="80" />
          </div>
          <div v-else class="task-items">
            <div
              v-for="task in overview?.overdueTasks || []"
              :key="task.id"
              class="task-item overdue"
            >
              <el-checkbox
                :model-value="task.status === 2"
                @change="val => val && handleCompleteTask(task.id)"
              />
              <div class="task-content" @click="openTaskDetail(task.id)">
                <div class="task-title">
                  <span class="name">{{ task.taskName }}</span>
                </div>
                <div class="task-meta">
                  <el-tag :type="getPriorityType(task.priority)" size="small">
                    {{ task.priorityName || '普通' }}
                  </el-tag>
                  <span class="deadline">
                    截止：{{ formatDeadline(task.deadline) }}
                  </span>
                </div>
              </div>
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>

      <div class="statistics" v-if="overview?.statistics">
        <el-progress
          :percentage="overview.statistics.completionRate || 0"
          :stroke-width="8"
          :format="p => `${p.toFixed(0)}%`"
        />
        <span class="stats-text">
          今日已完成 {{ overview.statistics.completedTasks }} / {{ overview.statistics.totalTasks }} 项待办
        </span>
      </div>
    </el-card>

    <!-- 为待办安排时间的对话框 -->
    <el-dialog v-model="arrangeDialogVisible" title="为待办安排时间" width="420px">
      <div v-if="currentTask">
        <p class="arrange-title">{{ currentTask.taskName }}</p>
        <el-form :model="arrangeForm" label-width="80px">
          <el-form-item label="开始时间">
            <el-date-picker
              v-model="arrangeForm.startTime"
              type="datetime"
              placeholder="选择开始时间"
              style="width: 100%"
            />
          </el-form-item>
          <el-form-item label="结束时间">
            <el-date-picker
              v-model="arrangeForm.endTime"
              type="datetime"
              placeholder="选择结束时间"
              style="width: 100%"
            />
          </el-form-item>
        </el-form>
      </div>
      <template #footer>
        <el-button @click="arrangeDialogVisible = false">取 消</el-button>
        <el-button type="primary" :loading="arrangeLoading" @click="submitArrange">
          确 定
        </el-button>
      </template>
    </el-dialog>
    <!-- 待办详情对话框（今日概览内独立查看与改状态） -->
    <el-dialog v-model="taskDialogVisible" title="待办详情" width="480px">
      <div v-if="taskDetail">
        <h3 class="detail-title">{{ taskDetail.taskName }}</h3>
        <p class="detail-desc" v-if="taskDetail.taskDesc">{{ taskDetail.taskDesc }}</p>
        <div class="detail-meta">
          <el-tag :type="getPriorityType(taskDetail.priority)" size="small">
            {{ taskDetail.priorityName || '普通' }}
          </el-tag>
          <span>类型：{{ taskDetail.taskTypeName || '未分类' }}</span>
          <span>截止：{{ formatDeadline(taskDetail.deadline) }}</span>
          <span>状态：{{ getStatusName(taskDetail.status) }}</span>
        </div>
      </div>
      <template #footer>
        <el-button @click="taskDialogVisible = false">关 闭</el-button>
        <el-button
          type="warning"
          :loading="taskStatusLoading"
          @click="changeTaskStatus(taskDetail?.id, 1)"
        >
          设为进行中
        </el-button>
        <el-button
          type="primary"
          :loading="taskStatusLoading"
          @click="changeTaskStatus(taskDetail?.id, 2)"
        >
          标记完成
        </el-button>
      </template>
    </el-dialog>

    <!-- 日程详情对话框 -->
    <el-dialog v-model="scheduleDialogVisible" title="日程详情" width="480px">
      <div v-if="scheduleDetail">
        <h3 class="detail-title">{{ scheduleDetail.title }}</h3>
        <p class="detail-desc" v-if="scheduleDetail.content">{{ scheduleDetail.content }}</p>
        <div class="detail-meta">
          <span>时间：{{ formatTimeRange(scheduleDetail.startTime, scheduleDetail.endTime) }}</span>
          <span v-if="scheduleDetail.location">地点：{{ scheduleDetail.location }}</span>
          <el-tag v-if="scheduleDetail.eventType === 2" type="success" size="small">
            待办执行
          </el-tag>
          <el-tag v-else type="info" size="small">独立事件</el-tag>
        </div>
      </div>
      <template #footer>
        <el-button @click="scheduleDialogVisible = false">关 闭</el-button>
        <el-button
          v-if="scheduleDetail?.taskId"
          type="primary"
          :loading="taskStatusLoading"
          @click="changeTaskStatus(scheduleDetail.taskId, 2)"
        >
          标记关联待办完成
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { Clock, ArrowRight, List, Calendar, Warning } from '@element-plus/icons-vue'
import { getTodayOverview } from '@/api/today'
import { updateTaskStatus, createScheduleForTask, getTaskById } from '@/api/task'
import { getScheduleById } from '@/api/schedule'

interface TodayTask {
  id: number
  taskName: string
  priority: number
  priorityName?: string
  status: number
  taskType?: number
  taskTypeName?: string
  deadline?: string
  overdue?: boolean
  hasSchedule?: boolean
}

interface TodaySchedule {
  id: number
  title: string
  startTime: string
  endTime: string
  eventType?: number
}

interface TodayStatistics {
  totalTasks: number
  completedTasks: number
  totalSchedules: number
  overdueCount: number
  completionRate: number
}

interface TodayOverview {
  todayTasks: TodayTask[]
  todaySchedules: TodaySchedule[]
  overdueTasks: TodayTask[]
  statistics: TodayStatistics
}

const router = useRouter()
const loading = ref(false)
const activeTab = ref('tasks')
const overview = ref<TodayOverview | null>(null)

const arrangeDialogVisible = ref(false)
const arrangeLoading = ref(false)
const currentTask = ref<TodayTask | null>(null)
const arrangeForm = ref<{ startTime: Date | null; endTime: Date | null }>({
  startTime: null,
  endTime: null,
})

// 本页内的任务 / 日程详情对话框
const taskDialogVisible = ref(false)
const scheduleDialogVisible = ref(false)
const taskDetail = ref<TodayTask | null>(null)
const scheduleDetail = ref<any | null>(null)
const taskStatusLoading = ref(false)

onMounted(() => {
  loadOverview()
})

async function loadOverview() {
  loading.value = true
  try {
    const data = await getTodayOverview()
    overview.value = data as TodayOverview
  } catch (error: any) {
    ElMessage.error(error?.message || '加载今日概览失败')
  } finally {
    loading.value = false
  }
}

async function handleCompleteTask(taskId: number) {
  await changeTaskStatus(taskId, 2)
}

async function changeTaskStatus(taskId?: number, status?: number) {
  if (!taskId || status === undefined) return
  taskStatusLoading.value = true
  try {
    await updateTaskStatus(taskId, status)
    ElMessage.success(status === 2 ? '已标记为完成' : '状态已更新为进行中')
    taskDialogVisible.value = false
    loadOverview()
  } catch (error: any) {
    ElMessage.error(error?.message || '操作失败')
  } finally {
    taskStatusLoading.value = false
  }
}

function goToTodayTasks() {
  router.push('/tasks/today')
}

async function openTaskDetail(taskId: number) {
  try {
    const data = await getTaskById(taskId)
    taskDetail.value = data as TodayTask
    taskDialogVisible.value = true
  } catch (error: any) {
    ElMessage.error(error?.message || '加载待办详情失败')
  }
}

async function openScheduleDetail(scheduleId: number) {
  try {
    const data = await getScheduleById(scheduleId)
    scheduleDetail.value = data
    scheduleDialogVisible.value = true
  } catch (error: any) {
    ElMessage.error(error?.message || '加载日程详情失败')
  }
}

function getPriorityType(priority: number) {
  switch (priority) {
    case 1:
      return 'danger'
    case 2:
      return 'warning'
    case 3:
      return 'info'
    default:
      return 'info'
  }
}

function formatDeadline(deadline?: string) {
  if (!deadline) return '未设置'
  const date = new Date(deadline)
  if (Number.isNaN(date.getTime())) return deadline
  const m = String(date.getMonth() + 1).padStart(2, '0')
  const d = String(date.getDate()).padStart(2, '0')
  const h = String(date.getHours()).padStart(2, '0')
  const mi = String(date.getMinutes()).padStart(2, '0')
  return `${m}-${d} ${h}:${mi}`
}

function formatTimeRange(start?: string, end?: string) {
  if (!start || !end) return ''
  const s = new Date(start)
  const e = new Date(end)
  if (Number.isNaN(s.getTime()) || Number.isNaN(e.getTime())) return ''
  const fmt = (d: Date) => `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`
  return `${fmt(s)} - ${fmt(e)}`
}

function openArrangeDialog(task: TodayTask) {
  currentTask.value = task
  const start = new Date()
  const end = new Date(start.getTime() + 60 * 60 * 1000)
  arrangeForm.value = { startTime: start, endTime: end }
  arrangeDialogVisible.value = true
}

function formatDateTimeForApi(date: Date | null): string | null {
  if (!date) return null
  const y = date.getFullYear()
  const m = String(date.getMonth() + 1).padStart(2, '0')
  const d = String(date.getDate()).padStart(2, '0')
  const h = String(date.getHours()).padStart(2, '0')
  const mi = String(date.getMinutes()).padStart(2, '0')
  const s = String(date.getSeconds()).padStart(2, '0')
  return `${y}-${m}-${d}T${h}:${mi}:${s}`
}

async function submitArrange() {
  if (!currentTask.value) return
  if (!arrangeForm.value.startTime || !arrangeForm.value.endTime) {
    ElMessage.warning('请选择开始和结束时间')
    return
  }
  arrangeLoading.value = true
  try {
    const payload = {
      title: currentTask.value.taskName,
      content: '',
      location: '',
      startTime: formatDateTimeForApi(arrangeForm.value.startTime),
      endTime: formatDateTimeForApi(arrangeForm.value.endTime),
      reminder: 0,
    }
    await createScheduleForTask(currentTask.value.id, payload)
    ElMessage.success('已为待办安排时间')
    arrangeDialogVisible.value = false
    loadOverview()
  } catch (error: any) {
    ElMessage.error(error?.message || '安排失败')
  } finally {
    arrangeLoading.value = false
  }
}
</script>

<style scoped>
.today-overview {
  margin-top: 16px;
}

.overview-card {
  border-radius: 12px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}

.overview-tabs {
  margin-top: -10px;
}

.tab-label {
  display: flex;
  align-items: center;
  gap: 6px;
}

.tab-badge {
  margin-left: 4px;
}

.task-items,
.schedule-items {
  display: flex;
  flex-direction: column;
  gap: 8px;
  max-height: 280px;
  overflow-y: auto;
  padding-right: 4px;
}

.task-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 12px;
  background: #f5f7fa;
  border-radius: 8px;
}

.task-item.overdue {
  background: #fef0f0;
  border-left: 3px solid #f56c6c;
}

.task-content {
  flex: 1;
  min-width: 0;
  cursor: pointer;
}

.task-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  color: #303133;
  margin-bottom: 4px;
}

.task-meta {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  color: #909399;
}

.deadline {
  color: #909399;
}

.schedule-item {
  padding: 8px 10px;
  border-radius: 8px;
  border: 1px solid #ebeef5;
  cursor: pointer;
}

.schedule-item:hover {
  background: #f5f7fa;
}

.schedule-item .time {
  font-size: 13px;
  color: #606266;
}

.schedule-item .title {
  font-size: 14px;
  font-weight: 500;
  color: #303133;
  margin-top: 2px;
}

.schedule-item .meta {
  margin-top: 4px;
}

.statistics {
  margin-top: 16px;
  padding-top: 10px;
  border-top: 1px solid #ebeef5;
}

.stats-text {
  display: block;
  margin-top: 6px;
  font-size: 13px;
  color: #909399;
  text-align: center;
}

.empty-block {
  padding: 16px 0;
}

.arrange-title {
  font-weight: 600;
  margin-bottom: 12px;
}
</style>

