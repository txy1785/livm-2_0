<template>
  <div class="page-shell">
    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="page-header">
          <div class="left">
            <h2>任务列表</h2>
            <p class="page-subtitle">统一管理你的待办与任务</p>
          </div>
          <div class="right">
            <div class="manage-tip">在这里创建/管理待办任务</div>
            <el-button class="soft-btn" @click="handleExport">
              <el-icon><Download /></el-icon>
              导出CSV
            </el-button>
            <el-button class="soft-btn" @click="goTodayTasks">
              <el-icon><Calendar /></el-icon>
              今日待办
            </el-button>
            <el-button class="add-btn" type="primary" @click="openCreateDialog">
              新建任务
            </el-button>
          </div>
        </div>
      </template>

      <div class="todo-sections" v-loading="loading">
        <section class="todo-block">
          <h3 class="block-title">待完成 ({{ incompleteTasks.length }})</h3>
          <div v-if="incompleteTasks.length === 0" class="empty-tip">暂无待完成任务</div>
          <div v-else class="task-card-list">
            <div v-for="item in incompleteTasks" :key="item.id" class="task-card-item">
              <div class="task-main" @click="openEditDialog(item)">
                <div class="task-name">{{ item.taskName }}</div>
                <div class="task-desc">{{ item.taskDesc || '暂无描述' }}</div>
                <div class="task-meta">
                  <el-tag :type="getPriorityType(item.priority)" size="small">{{ getPriorityName(item.priority) }}优先级</el-tag>
                  <span class="task-time" v-if="item.deadline">{{ formatDateTime(item.deadline) }}</span>
                </div>
              </div>
              <div class="task-actions">
                <el-button type="warning" link @click="handleSetToday(item)">设为今日待办</el-button>
                <el-button type="success" link @click="toggleStatus(item)">完成</el-button>
                <el-button type="danger" link @click="handleDelete(item)">删除</el-button>
              </div>
            </div>
          </div>
        </section>

        <section class="todo-block">
          <h3 class="block-title">已完成 ({{ completedTasks.length }})</h3>
          <div v-if="completedTasks.length === 0" class="empty-tip">暂无已完成任务</div>
          <div v-else class="task-card-list">
            <div v-for="item in completedTasks" :key="item.id" class="task-card-item done">
              <div class="task-main" @click="openEditDialog(item)">
                <div class="task-name">{{ item.taskName }}</div>
                <div class="task-desc">{{ item.taskDesc || '暂无描述' }}</div>
                <div class="task-meta">
                  <el-tag type="success" size="small">已完成</el-tag>
                  <span class="task-time" v-if="item.deadline">{{ formatDateTime(item.deadline) }}</span>
                </div>
              </div>
              <div class="task-actions">
                <el-button type="warning" link @click="handleSetToday(item)">设为今日待办</el-button>
                <el-button type="warning" link @click="toggleStatus(item)">恢复待办</el-button>
                <el-button type="danger" link @click="handleDelete(item)">删除</el-button>
              </div>
            </div>
          </div>
        </section>
      </div>
    </el-card>

    <!-- 新建 / 编辑任务对话框 -->
    <el-dialog
      v-model="dialogVisible"
      width="520px"
      class="task-dialog"
      destroy-on-close
    >
      <template #header>
        <div class="task-dialog-header">
          <h3>{{ isEdit ? '编辑任务' : '新建任务' }}</h3>
          <p>{{ isEdit ? '更新当前待办任务信息' : '创建一个新的待办任务' }}</p>
        </div>
      </template>

      <el-form
        :model="form"
        :rules="rules"
        ref="formRef"
        class="task-form"
        label-position="top"
      >
        <div class="form-grid">
          <el-form-item label="任务名称" prop="taskName" required>
            <el-input v-model="form.taskName" maxlength="100" show-word-limit placeholder="例如：团队周会" />
          </el-form-item>

          <el-form-item label="任务描述（可选）">
            <el-input
              v-model="form.taskDesc"
              type="textarea"
              :rows="3"
              maxlength="1000"
              show-word-limit
              placeholder="添加更多详情..."
            />
          </el-form-item>

          <el-form-item label="任务类型">
            <el-select v-model="form.taskType" placeholder="请选择类型" style="width: 100%">
              <el-option label="日常" :value="1" />
              <el-option label="工作" :value="2" />
              <el-option label="学习" :value="3" />
            </el-select>
          </el-form-item>

          <template v-if="showAdvanced">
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

            <el-form-item label="截止时间">
              <el-date-picker
                v-model="form.deadline"
                type="datetime"
                format="YYYY-MM-DD HH:mm"
                value-format="YYYY-MM-DDTHH:mm:ss"
                placeholder="选择截止时间"
                style="width: 100%"
              />
            </el-form-item>

            <div class="form-switch-row">
              <span class="switch-label">重复设置</span>
              <div class="switch-right">
                <el-switch v-model="form.isRepeat" />
                <span class="repeat-tip">{{ form.isRepeat ? '开启周期性任务' : '普通任务' }}</span>
              </div>
            </div>

            <template v-if="form.isRepeat">
              <el-form-item label="重复频率">
                <el-select v-model="form.repeatType" placeholder="选择重复频率" style="width: 100%">
                  <el-option label="每日" :value="1" />
                  <el-option label="每周" :value="2" />
                  <el-option label="每月" :value="3" />
                </el-select>
              </el-form-item>

              <el-form-item label="结束条件">
                <el-radio-group v-model="form.repeatEndType">
                  <el-radio :value="1">永不结束</el-radio>
                  <el-radio :value="2">指定日期</el-radio>
                  <el-radio :value="3">重复次数</el-radio>
                </el-radio-group>
              </el-form-item>

              <el-form-item v-if="form.repeatEndType === 2" label="结束日期">
                <el-date-picker
                  v-model="form.repeatEndDate"
                  type="date"
                  placeholder="选择结束日期"
                  style="width: 100%"
                />
              </el-form-item>

              <el-form-item v-if="form.repeatEndType === 3" label="重复次数">
                <el-input-number
                  v-model="form.repeatCount"
                  :min="1"
                  :max="999"
                  placeholder="输入重复次数"
                  style="width: 100%"
                />
              </el-form-item>
            </template>
          </template>
        </div>

        <div class="advanced-toggle" @click="showAdvanced = !showAdvanced">
          <span>{{ showAdvanced ? '收起选项' : '更多选项' }}</span>
        </div>
      </el-form>

      <template #footer>
        <div class="task-dialog-footer">
          <el-button class="cancel-btn" @click="dialogVisible = false">取消</el-button>
          <el-button class="submit-btn" type="primary" :loading="dialogLoading" @click="handleSubmit">保存</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox, FormInstance, FormRules } from 'element-plus'
import { Download, Calendar } from '@element-plus/icons-vue'
import {
  pageTasks,
  getTaskById,
  createTask,
  updateTask,
  updateTaskStatus,
  setTaskAsToday,
  deleteTask,
} from '@/api/task'

const route = useRoute()
const router = useRouter()

const loading = ref(false)
const tableData = ref<any[]>([])
const pageNum = ref(1)
const pageSize = ref(200)

const dialogVisible = ref(false)
const dialogLoading = ref(false)
const isEdit = ref(false)
const showAdvanced = ref(false)
const formRef = ref<FormInstance>()

const form = reactive<any>({
  id: null,
  taskName: '',
  taskDesc: '',
  taskType: 1,
  priority: 2,
  status: 0,
  deadline: null,
  isRepeat: false,
  repeatType: 1, // 1-每日，2-每周，3-每月
  repeatEndType: 1, // 1-永不，2-指定日期，3-重复次数
  repeatEndDate: null,
  repeatCount: 10,
})

const rules: FormRules = {
  taskName: [{ required: true, message: '请输入任务名称', trigger: 'blur' }],
}

const incompleteTasks = computed(() =>
  tableData.value.filter((item) => item.status !== 2),
)
const completedTasks = computed(() =>
  tableData.value.filter((item) => item.status === 2),
)

async function loadData() {
  loading.value = true
  try {
    const res: any = await pageTasks({ pageNum: pageNum.value, pageSize: pageSize.value }, {})
    tableData.value = res?.records || []
  } catch (error: any) {
    ElMessage.error(error.message || '加载任务列表失败')
  } finally {
    loading.value = false
  }
}


function openCreateDialog() {
  isEdit.value = false
  showAdvanced.value = false
  Object.assign(form, {
    id: null,
    taskName: '',
    taskDesc: '',
    taskType: 1,
    priority: 2,
    status: 0,
    deadline: null,
    isRepeat: false,
    repeatType: 1,
    repeatEndType: 1,
    repeatEndDate: null,
    repeatCount: 10,
  })
  dialogVisible.value = true
}

function goTodayTasks() {
  router.push('/tasks/today')
}

function openEditDialog(row: any) {
  isEdit.value = true
  showAdvanced.value = true
  Object.assign(form, {
    id: row.id,
    taskName: row.taskName,
    taskDesc: row.taskDesc,
    taskType: row.taskType,
    priority: row.priority,
    status: row.status,
    deadline: row.deadline,
    isRepeat: row.repeatType != null && row.repeatType > 0,
    repeatType: row.repeatType || 1,
    repeatEndType: row.repeatEndType || 1,
    repeatEndDate: row.repeatEndDate,
    repeatCount: row.repeatCount || 10,
  })
  dialogVisible.value = true
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    dialogLoading.value = true
    try {
      const taskData: any = {
        taskName: form.taskName,
        taskDesc: form.taskDesc,
        taskType: form.taskType,
        priority: form.priority,
        status: form.status,
        deadline: form.deadline,
      }
      
      // 如果是周期性任务，添加重复相关字段
      if (form.isRepeat) {
        taskData.repeatType = form.repeatType
        taskData.repeatEndType = form.repeatEndType
        if (form.repeatEndType === 2) {
          taskData.repeatEndDate = form.repeatEndDate
        }
        if (form.repeatEndType === 3) {
          taskData.repeatCount = form.repeatCount
        }
      }
      
      if (isEdit.value && form.id) {
        taskData.id = form.id
        await updateTask(taskData)
        ElMessage.success('更新成功')
      } else {
        await createTask(taskData)
        ElMessage.success('创建成功')
      }
      dialogVisible.value = false
      loadData()
    } catch (error: any) {
      ElMessage.error(error.message || '保存失败')
    } finally {
      dialogLoading.value = false
    }
  })
}

async function toggleStatus(row: any) {
  const targetStatus = row.status === 2 ? 0 : 2
  try {
    await updateTaskStatus(row.id, targetStatus)
    ElMessage.success('状态已更新')
    loadData()
  } catch (error: any) {
    ElMessage.error(error.message || '更新状态失败')
  }
}

async function handleDelete(row: any) {
  try {
    await ElMessageBox.confirm(`确定要删除任务「${row.taskName}」吗？`, '提示', {
      type: 'warning',
    })
    await deleteTask(row.id)
    ElMessage.success('删除成功')
    loadData()
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
  }
}

async function handleSetToday(row: any) {
  try {
    await ElMessageBox.confirm('是否设为今日待办？', '提示', { type: 'warning' })
    await setTaskAsToday(row.id)
    ElMessage.success('已设为今日待办')
    loadData()
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '设置失败')
    }
  }
}

function getTaskTypeName(taskType: number) {
  switch (taskType) {
    case 1:
      return '日常'
    case 2:
      return '工作'
    case 3:
      return '学习'
    default:
      return '未知'
  }
}

function getPriorityName(priority: number) {
  switch (priority) {
    case 1:
      return '高'
    case 2:
      return '中'
    case 3:
      return '低'
    default:
      return '未知'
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

function getStatusName(status: number) {
  switch (status) {
    case 0:
      return '待办'
    case 1:
      return '进行中'
    case 2:
      return '已完成'
    default:
      return '未知'
  }
}

function getStatusType(status: number) {
  switch (status) {
    case 0:
      return 'info'
    case 1:
      return 'warning'
    case 2:
      return 'success'
    default:
      return 'info'
  }
}

function getRepeatTypeName(repeatType: number) {
  switch (repeatType) {
    case 1:
      return '每日'
    case 2:
      return '每周'
    case 3:
      return '每月'
    default:
      return ''
  }
}

async function handleExport() {
  try {
    const response = await fetch('/api/front/export/tasks/csv', {
      headers: {
        Authorization: `Bearer ${(await import('@/stores/user')).useUserStore().token}`,
      },
    })
    const blob = await response.blob()
    const url = window.URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    link.download = `tasks_${new Date().toISOString().split('T')[0]}.csv`
    document.body.appendChild(link)
    link.click()
    document.body.removeChild(link)
    window.URL.revokeObjectURL(url)
    ElMessage.success('导出成功')
  } catch (error: any) {
    ElMessage.error(error.message || '导出失败')
  }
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


onMounted(async () => {
  loadData()
  
  // 检查是否有taskId参数，如果有则自动打开编辑对话框
  const taskId = route.query.taskId
  if (taskId) {
    const id = typeof taskId === 'string' ? parseInt(taskId) : Number(taskId)
    if (!isNaN(id)) {
      try {
        const task = await getTaskById(id)
        openEditDialog(task)
      } catch (error: any) {
        ElMessage.error(error.message || '加载任务失败')
      }
    }
  }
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
.page-header .right {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}
.manage-tip {
  font-size: 12px;
  color: #7a6a5b;
  margin-right: 4px;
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
  font-size: 13px;
  font-weight: 400;
  color: #4a3a30;
}

.soft-btn {
  border-radius: 16px;
  border-color: #e6d8c8;
  background: #f7efe4;
  color: #7d5c3f;
  font-weight: 400;
}

.add-btn {
  border-radius: 16px;
  border-color: #efc9a6;
  background: #efc9a6;
  color: #fff;
  font-weight: 400;
}

.todo-sections {
  margin-top: 20px;
  display: flex;
  flex-direction: column;
  gap: 16px;
  
}

.todo-block {
  background: #f6f1ea;
  border: 1px solid #e6dfd6;
  border-radius: 18px;
  padding: 16px;
}

.block-title {
  margin: 0 0 12px;
  font-size: 20px;
  line-height: 1.2;
  font-weight: 400;
  color: #2a1f17;
}

.task-dialog :deep(.el-dialog) {
  border-radius: 14px;
  padding: 0;
  background: rgb(252, 248, 241);
  border: 1px solid rgb(252, 248, 241);
}

.task-dialog :deep(.el-dialog__header),
.task-dialog :deep(.el-dialog__body),
.task-dialog :deep(.el-dialog__footer) {
  background: rgb(252, 248, 241);
}

.task-dialog :deep(.el-dialog__body) {
  padding: 16px;
  border-radius: 14px;
}

.task-dialog-header h3 {
  margin: 0;
  font-size: 20px;
  line-height: 28px;
  font-weight: 600;
  color: #111827;
}

.task-dialog-header p {
  margin: 4px 0 0;
  font-size: 14px;
  line-height: 20px;
  color: #6b7280;
}

.task-form {
  padding: 12px 16px 16px;
  background: rgb(252, 248, 241);
  border-radius: 12px;
}

.form-grid {
  display: grid;
  gap: 14px;
}

.task-form :deep(.el-form-item) {
  
  margin-bottom: 0;
}

.task-form :deep(.el-form-item__label) {
  padding: 0;
  margin-bottom: 6px;
  font-size: 14px;
  line-height: 20px;
  font-weight: 500;
  color: #111827;
}

.task-form :deep(.el-input__wrapper),
.task-form :deep(.el-select__wrapper),
.task-form :deep(.el-date-editor.el-input__wrapper) {
  min-height: 40px;
  border-radius: 10px;
  box-shadow: 0 0 0 1px #e5e7eb inset, 0 2px 6px rgba(17, 24, 39, 0.05);
  background: #fff;
}

.task-form :deep(.el-textarea__inner) {
  border-radius: 10px;
  box-shadow: 0 0 0 1px #e5e7eb inset, 0 2px 6px rgba(17, 24, 39, 0.05);
  min-height: 78px !important;
}

.task-form :deep(.el-input__wrapper.is-focus),
.task-form :deep(.el-select__wrapper.is-focus),
.task-form :deep(.el-date-editor.el-input__wrapper.is-focus),
.task-form :deep(.el-textarea__inner:focus) {
  box-shadow: 0 0 0 1px rgb(238, 190, 151) inset, 0 2px 6px rgba(17, 24, 39, 0.05);
}

.form-switch-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  min-height: 40px;
}

.switch-label {
  font-size: 14px;
  line-height: 20px;
  font-weight: 500;
  color: #111827;
}

.switch-right {
  display: flex;
  align-items: center;
  gap: 10px;
}

.repeat-tip {
  font-size: 13px;
  color: #6b7280;
}

.advanced-toggle {
  margin-top: 14px;
  display: flex;
  justify-content: center;
  color: #6b7280;
  font-size: 14px;
  line-height: 20px;
  cursor: pointer;
  user-select: none;
}

.task-dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
}

.cancel-btn,
.submit-btn {
  min-width: 72px;
  border-radius: 8px;
}

.cancel-btn {
  border-color: rgb(238, 190, 151);
  background: rgb(252, 248, 241);
  color: #7c5b3c;
}

.submit-btn {
  background: rgb(238, 190, 151);
  border-color: rgb(238, 190, 151);
  color: #fff;
}

.task-card-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.task-card-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  padding: 14px 16px;
  border-radius: 16px;
  border: 1px solid #e6dfd6;
  background: #f9f6f1;
}

.task-card-item.done {
  opacity: 0.8;
}

.task-main {
  min-width: 0;
  flex: 1;
  cursor: pointer;
}

.task-name {
  font-size: 14px;
  font-weight: 400;
  color: #2a1f17;
}

.task-desc {
  margin-top: 4px;
  font-size: 10px;
  font-weight: 400;
  color: #6d6257;
}

.task-meta {
  margin-top: 8px;
  display: flex;
  align-items: center;
  gap: 8px;
  font-weight: 400;
}

.task-time {
  font-size: 8px;
  font-weight: 400;
  color: #8a8176;
}

.task-actions {
  display: flex;
  align-items: center;
  gap: 4px;
  flex-shrink: 0;
}

.task-actions :deep(.el-button) {
  font-size: 10px;
  font-weight: 400;
}

.empty-tip {
  padding: 18px;
  border: 1px dashed #dfd5c8;
  border-radius: 12px;
  color: #8a8176;
  text-align: center;
  font-size: 10px;
  font-weight: 400;
}

@media (max-width: 900px) {
  .quick-add-row {
    grid-template-columns: 1fr;
  }

  .task-card-item {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>

