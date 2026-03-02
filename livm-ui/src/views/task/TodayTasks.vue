<template>
  <div class="today-tasks-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <h2>今日任务</h2>
          <el-button type="primary" @click="handleRefresh">
            <el-icon><Refresh /></el-icon>
            刷新
          </el-button>
        </div>
      </template>

      <div v-loading="loading" class="tasks-container">
        <template v-if="!loading">
          <EmptyState
            v-if="todayTasks.length === 0 && overdueTasks.length === 0"
            type="task"
            @action="handleCreateTask"
          />

          <template v-else>
            <div v-if="todayTasks.length > 0">
              <h3 class="section-title">今日到期 / 进行中</h3>
              <div class="tasks-grid">
                <TaskCard
                  v-for="task in todayTasks"
                  :key="task.id"
                  :task="task"
                  @click="handleTaskClick"
                />
              </div>
            </div>

            <div v-if="overdueTasks.length > 0" class="overdue-section">
              <h3 class="section-title">逾期未完成</h3>
              <div class="tasks-grid">
                <TaskCard
                  v-for="task in overdueTasks"
                  :key="task.id"
                  :task="task"
                  @click="handleTaskClick"
                />
              </div>
            </div>
          </template>
        </template>
      </div>
    </el-card>

    <!-- 任务详情/编辑对话框 -->
    <el-dialog
      v-model="dialogVisible"
      title="任务详情"
      width="600px"
      :close-on-click-modal="false"
    >
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="任务名称" prop="taskName">
          <el-input v-model="form.taskName" maxlength="100" show-word-limit />
        </el-form-item>

        <el-form-item label="任务描述">
          <el-input
            v-model="form.taskDesc"
            type="textarea"
            :rows="3"
            maxlength="1000"
            show-word-limit
          />
        </el-form-item>

        <el-form-item label="任务类型">
          <el-select v-model="form.taskType" placeholder="请选择类型" style="width: 100%">
            <el-option label="日常" :value="1" />
            <el-option label="工作" :value="2" />
            <el-option label="学习" :value="3" />
          </el-select>
        </el-form-item>

        <el-form-item label="优先级">
          <el-select v-model="form.priority" placeholder="请选择优先级" style="width: 100%">
            <el-option label="高" :value="1" />
            <el-option label="中" :value="2" />
            <el-option label="低" :value="3" />
          </el-select>
        </el-form-item>

        <el-form-item label="状态">
          <el-select v-model="form.status" placeholder="请选择状态" style="width: 100%">
            <el-option label="待办" :value="0" />
            <el-option label="进行中" :value="1" />
            <el-option label="已完成" :value="2" />
          </el-select>
        </el-form-item>

        <el-form-item label="开始时间">
          <el-date-picker
            v-model="form.startTime"
            type="datetime"
            value-format="YYYY-MM-DDTHH:mm:ss"
            placeholder="选择开始时间"
            style="width: 100%"
          />
        </el-form-item>

        <el-form-item label="截止时间" prop="endTime">
          <el-date-picker
            v-model="form.endTime"
            type="datetime"
            value-format="YYYY-MM-DDTHH:mm:ss"
            placeholder="选择截止时间（可延期）"
            style="width: 100%"
          />
          <div class="form-tip" v-if="form.overdue">
            <el-icon><Warning /></el-icon>
            <span>此任务已逾期，建议延长截止时间。</span>
          </div>
        </el-form-item>
      </el-form>

      <template #footer>
        <div class="dialog-footer">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="warning" :loading="dialogLoading" @click="handleExtendTask">
            仅延期
          </el-button>
          <el-button type="primary" :loading="dialogLoading" @click="handleSave">
            保存修改
          </el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import type { FormInstance, FormRules } from 'element-plus'
import { ElMessage } from 'element-plus'
import { Refresh, Warning } from '@element-plus/icons-vue'
import TaskCard from '@/components/TaskCard.vue'
import EmptyState from '@/components/EmptyState.vue'
import { extendTask, getTaskById, getTodayTasks, updateTask } from '@/api/task'
import { useRouter } from 'vue-router'

const router = useRouter()

type Task = any

const loading = ref(false)
const todayTasks = ref<Task[]>([])
const overdueTasks = ref<Task[]>([])

// dialog
const dialogVisible = ref(false)
const dialogLoading = ref(false)
const formRef = ref<FormInstance>()

const form = reactive<{
  id: number | null
  taskName: string
  taskDesc: string
  taskType: number
  priority: number
  status: number
  startTime: string | null
  endTime: string | null
  overdue: boolean
}>({
  id: null,
  taskName: '',
  taskDesc: '',
  taskType: 1,
  priority: 2,
  status: 0,
  startTime: null,
  endTime: null,
  overdue: false,
})

const rules: FormRules = {
  taskName: [{ required: true, message: '请输入任务名称', trigger: 'blur' }],
}

async function loadTodayTasks() {
  loading.value = true
  try {
    const list = (await getTodayTasks()) as any[]
    const start = new Date()
    start.setHours(0, 0, 0, 0)
    const end = new Date()
    end.setHours(23, 59, 59, 999)

    const today: Task[] = []
    const overdue: Task[] = []

    for (const t of list || []) {
      const endTime = t?.endTime ? new Date(t.endTime) : null
      const isToday = !!endTime && endTime >= start && endTime <= end
      if (isToday || t?.status === 1) {
        today.push(t)
      } else if (t?.overdue) {
        overdue.push(t)
      }
    }
    todayTasks.value = today
    overdueTasks.value = overdue
  } catch (error: any) {
    ElMessage.error(error?.message || '加载今日任务失败')
    todayTasks.value = []
    overdueTasks.value = []
  } finally {
    loading.value = false
  }
}

function handleRefresh() {
  loadTodayTasks()
}

function handleCreateTask() {
  router.push('/tasks')
}

async function handleTaskClick(task: any) {
  try {
    const taskDetail = await getTaskById(task.id)
    Object.assign(form, {
      id: taskDetail.id,
      taskName: taskDetail.taskName || '',
      taskDesc: taskDetail.taskDesc || '',
      taskType: taskDetail.taskType ?? 1,
      priority: taskDetail.priority ?? 2,
      status: taskDetail.status ?? 0,
      startTime: taskDetail.startTime || null,
      endTime: taskDetail.endTime || null,
      overdue: taskDetail.overdue || false,
    })
    dialogVisible.value = true
  } catch (error: any) {
    ElMessage.error(error?.message || '加载任务详情失败')
  }
}

async function handleExtendTask() {
  if (dialogLoading.value) return
  if (!form.id) return
  if (!form.endTime) {
    ElMessage.warning('请选择新的截止时间')
    return
  }

  dialogLoading.value = true
  try {
    await extendTask(form.id, form.endTime)
    ElMessage.success('任务已延期')
    dialogVisible.value = false
    setTimeout(() => {
      loadTodayTasks()
    }, 100)
  } catch (error: any) {
    ElMessage.error(error?.message || '延期失败')
  } finally {
    dialogLoading.value = false
  }
}

async function handleSave() {
  if (!formRef.value) return

  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return

  dialogLoading.value = true
  try {
    await updateTask({
      id: form.id,
      taskName: form.taskName,
      taskDesc: form.taskDesc,
      taskType: form.taskType,
      priority: form.priority,
      status: form.status,
      startTime: form.startTime,
      endTime: form.endTime,
    })
    ElMessage.success('保存成功')
    dialogVisible.value = false
    loadTodayTasks()
  } catch (error: any) {
    ElMessage.error(error?.message || '保存失败')
  } finally {
    dialogLoading.value = false
  }
}

onMounted(() => {
  loadTodayTasks()
})
</script>

<style scoped>
.today-tasks-page {
  padding: 20px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.page-header h2 {
  margin: 0;
  font-size: 20px;
  color: #303133;
}

.tasks-container {
  min-height: 200px;
}

.section-title {
  margin: 0 0 8px;
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.overdue-section {
  margin-top: 24px;
}

.tasks-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
  gap: 16px;
}

@media (max-width: 768px) {
  .tasks-grid {
    grid-template-columns: 1fr;
  }
}

.form-tip {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-top: 6px;
  color: #e6a23c;
  font-size: 12px;
}

.form-tip .el-icon {
  font-size: 14px;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
}
</style>

