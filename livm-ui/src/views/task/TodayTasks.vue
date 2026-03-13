<template>
  <div class="page-shell">
    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="page-header">
          <div class="left">
            <h2>待办事项</h2>
            <p class="page-subtitle">管理你的日常任务</p>
          </div>
          <el-button class="add-btn" type="primary" @click="handleRefresh">
            <el-icon><Refresh /></el-icon>
            刷新
          </el-button>
        </div>
      </template>

      <div class="list-panel">
        <div v-loading="loading" class="tasks-container">
          <template v-if="!loading">
            <EmptyState
              v-if="todayTasks.length === 0 && overdueTasks.length === 0"
              type="task"
              @action="handleCreateTask"
            />

            <template v-else>
              <div v-if="todayTasks.length > 0" class="todo-section">
                <h3 class="section-title">待完成 ({{ todayTasks.length }})</h3>
                <div class="tasks-grid">
                  <TaskCard
                    v-for="task in todayTasks"
                    :key="task.id"
                    :task="task"
                    @click="handleTaskClick"
                    @complete="handleCompleteTask"
                  />
                </div>
              </div>

              <div v-if="overdueTasks.length > 0" class="overdue-section">
                <h3 class="section-title">逾期未完成 ({{ overdueTasks.length }})</h3>
                <div class="tasks-grid">
                  <TaskCard
                    v-for="task in overdueTasks"
                    :key="task.id"
                    :task="task"
                    @click="handleTaskClick"
                    @complete="handleCompleteTask"
                  />
                </div>
              </div>

              <div v-if="completedTasks.length > 0" class="completed-section">
                <div class="section-header" @click="toggleCompleted">
                  <h3 class="section-title">已完成 ({{ completedTasks.length }})</h3>
                  <el-button class="collapse-btn" link type="primary">
                    {{ showCompleted ? '收起' : '展开' }}
                  </el-button>
                </div>
                <div v-show="showCompleted" class="tasks-grid">
                  <TaskCard
                    v-for="task in completedTasks"
                    :key="task.id"
                    :task="task"
                    @click="handleTaskClick"
                    @complete="handleCompleteTask"
                  />
                </div>
              </div>
            </template>
          </template>
        </div>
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

        <el-form-item label="截止时间" prop="deadline">
          <el-date-picker
            v-model="form.deadline"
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
import { extendTask, getTaskById, getTodayTasks, updateTask, updateTaskStatus } from '@/api/task'
import { useRouter } from 'vue-router'

const router = useRouter()

type Task = any

const loading = ref(false)
const todayTasks = ref<Task[]>([])
const overdueTasks = ref<Task[]>([])
const completedTasks = ref<Task[]>([])
const showCompleted = ref(false)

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
  deadline: string | null
  overdue: boolean
}>({
  id: null,
  taskName: '',
  taskDesc: '',
  taskType: 1,
  priority: 2,
  status: 0,
  deadline: null,
  overdue: false,
})

const rules: FormRules = {
  taskName: [{ required: true, message: '请输入任务名称', trigger: 'blur' }],
  deadline: [{ required: true, message: '请选择截止时间', trigger: 'change' }],
}

async function loadTodayTasks() {
  loading.value = true
  try {
    const list = (await getTodayTasks()) as any[]
    todayTasks.value = (list || []).filter(t => !t.overdue && t.status !== 2)
    overdueTasks.value = (list || []).filter(t => t.overdue && t.status !== 2)
    completedTasks.value = (list || []).filter(t => t.status === 2)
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

function toggleCompleted() {
  showCompleted.value = !showCompleted.value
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
      deadline: taskDetail.deadline || null,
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
  if (!form.deadline) {
    ElMessage.warning('请选择新的截止时间')
    return
  }

  dialogLoading.value = true
  try {
    await extendTask(form.id, form.deadline)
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
      deadline: form.deadline,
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

async function handleCompleteTask(task: any) {
  if (!task?.id) return
  if (task.status === 2) return
  try {
    await updateTaskStatus(task.id, 2)
    ElMessage.success('任务已完成')
    loadTodayTasks()
  } catch (error: any) {
    ElMessage.error(error?.message || '操作失败')
  }
}

onMounted(() => {
  loadTodayTasks()
})
</script>

<style scoped>
.page-shell { padding: 4px; }
.panel-card {
  border-radius: 18px;
  border: 1px solid #e6dfd6;
  background: #f8f4ee;
  box-shadow: 0 1px 2px rgba(15, 23, 42, 0.05);
}
.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 16px;
}
.page-header .left {
  display: flex;
  flex-direction: column;
  gap: 4px;
}
.page-header h2 {
  margin: 0;
  font-size: 34px;
  line-height: 1.2;
  font-weight: 700;
  color: #2a1f17;
}
.page-subtitle {
  margin: 0;
  font-size: 22px;
  color: #4a3a30;
}

.add-btn {
  border-radius: 12px;
  border-color: #efc9a6;
  background: #efc9a6;
  color: #fff;
}

.list-panel {
  margin-top: 22px;
  padding: 16px;
  border-radius: 16px;
  background: #f6f1ea;
  border: 1px solid #e6dfd6;
}

.tasks-container {
  min-height: 200px;
}

.todo-section,
.overdue-section {
  margin-top: 0;
}

.section-title {
  margin: 0 0 14px;
  font-size: 32px;
  line-height: 1.2;
  font-weight: 700;
  color: #2a1f17;
}

.overdue-section {
  margin-top: 26px;
}

.completed-section {
  margin-top: 26px;
}

.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  cursor: pointer;
}

.collapse-btn {
  font-size: 14px;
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

