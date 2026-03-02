<template>
  <div class="task-list-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <div class="left">
            <h2>任务列表</h2>
          </div>
          <div class="right">
            <el-button @click="handleExport">
              <el-icon><Download /></el-icon>
              导出CSV
            </el-button>
            <el-button type="primary" @click="openCreateDialog">
              新建任务
            </el-button>
          </div>
        </div>
        <div class="filter-bar">
          <el-form :inline="true" :model="query">
            <el-form-item label="任务名称">
              <el-input
                v-model="query.taskName"
                placeholder="支持模糊搜索"
                clearable
                style="width: 200px"
              />
            </el-form-item>
            <el-form-item label="类型">
              <el-select v-model="query.taskType" placeholder="全部" clearable style="width: 140px">
                <el-option label="日常" :value="1" />
                <el-option label="工作" :value="2" />
                <el-option label="学习" :value="3" />
              </el-select>
            </el-form-item>
            <el-form-item label="优先级">
              <el-select v-model="query.priority" placeholder="全部" clearable style="width: 140px">
                <el-option label="高" :value="1" />
                <el-option label="中" :value="2" />
                <el-option label="低" :value="3" />
              </el-select>
            </el-form-item>
            <el-form-item label="状态">
              <el-select v-model="query.status" placeholder="全部" clearable style="width: 140px">
                <el-option label="待办" :value="0" />
                <el-option label="进行中" :value="1" />
                <el-option label="已完成" :value="2" />
              </el-select>
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="handleSearch">查询</el-button>
              <el-button @click="handleReset">重置</el-button>
            </el-form-item>
          </el-form>
        </div>
      </template>

      <!-- 批量操作工具栏 -->
      <div v-if="selectedTasks.length > 0" class="batch-toolbar">
        <span class="batch-info">已选择 {{ selectedTasks.length }} 项</span>
        <el-button-group>
          <el-button @click="handleBatchComplete" :disabled="batchProcessing">批量完成</el-button>
          <el-button @click="handleBatchInProgress" :disabled="batchProcessing">批量进行中</el-button>
          <el-button type="danger" @click="handleBatchDelete" :disabled="batchProcessing">批量删除</el-button>
          <el-button @click="clearSelection" :disabled="batchProcessing">取消选择</el-button>
        </el-button-group>
      </div>

      <!-- 批量操作进度对话框 -->
      <el-dialog
        v-model="batchProgressVisible"
        title="批量操作进度"
        :close-on-click-modal="false"
        :close-on-press-escape="false"
        :show-close="!batchProcessing"
        width="500px"
      >
        <div class="batch-progress-content">
          <div class="progress-info">
            <p class="progress-title">{{ batchOperationTitle }}</p>
            <p v-if="batchProgress.currentItem" class="current-item">
              正在处理：{{ batchProgress.currentItem }}
            </p>
          </div>
          
          <el-progress
            :percentage="batchProgressPercentage"
            :status="batchProgress.failed > 0 ? 'exception' : undefined"
            :stroke-width="8"
          />
          
          <div class="progress-stats">
            <div class="stat-item">
              <span class="stat-label">总数：</span>
              <span class="stat-value">{{ batchProgress.total }}</span>
            </div>
            <div class="stat-item success">
              <span class="stat-label">成功：</span>
              <span class="stat-value">{{ batchProgress.success }}</span>
            </div>
            <div class="stat-item error" v-if="batchProgress.failed > 0">
              <span class="stat-label">失败：</span>
              <span class="stat-value">{{ batchProgress.failed }}</span>
            </div>
            <div class="stat-item">
              <span class="stat-label">已完成：</span>
              <span class="stat-value">{{ batchProgress.completed }}/{{ batchProgress.total }}</span>
            </div>
          </div>

          <!-- 失败列表 -->
          <div v-if="batchErrors.length > 0" class="error-list">
            <el-alert
              type="error"
              :title="`${batchErrors.length} 个操作失败`"
              :closable="false"
              show-icon
            >
              <template #default>
                <ul class="error-items">
                  <li v-for="(error, index) in batchErrors" :key="index">
                    {{ error.itemName }}: {{ error.error }}
                  </li>
                </ul>
              </template>
            </el-alert>
          </div>
        </div>
        
        <template #footer>
          <el-button
            v-if="batchProcessing"
            type="danger"
            @click="handleCancelBatch"
            :loading="cancelling"
          >
            取消操作
          </el-button>
          <el-button
            v-else
            type="primary"
            @click="batchProgressVisible = false"
          >
            确定
          </el-button>
        </template>
      </el-dialog>

      <el-table
        v-loading="loading"
        :data="tableData"
        border
        style="width: 100%"
        @selection-change="handleSelectionChange"
      >
        <el-table-column type="selection" width="55" />
        <el-table-column prop="taskName" label="任务名称" min-width="180" show-overflow-tooltip>
          <template #default="{ row }">
            <span>{{ row.taskName }}</span>
            <el-tag v-if="row.repeatType" type="info" size="small" style="margin-left: 8px">
              {{ getRepeatTypeName(row.repeatType) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="taskType" label="类型" width="100">
          <template #default="{ row }">
            <el-tag size="small">{{ getTaskTypeName(row.taskType) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="priority" label="优先级" width="100">
          <template #default="{ row }">
            <el-tag :type="getPriorityType(row.priority)" size="small">
              {{ getPriorityName(row.priority) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="getStatusType(row.status)" size="small">
              {{ getStatusName(row.status) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="endTime" label="截止时间" width="180">
          <template #default="{ row }">
            <span v-if="row.endTime">{{ formatDateTime(row.endTime) }}</span>
            <span v-else class="text-muted">无</span>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="180">
          <template #default="{ row }">
            <span>{{ formatDateTime(row.createTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link size="small" @click="openEditDialog(row)">
              编辑
            </el-button>
            <el-button type="warning" link size="small" @click="toggleStatus(row)">
              {{ row.status === 2 ? '设为待办' : '完成' }}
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
    </el-card>

    <!-- 新建 / 编辑任务对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑任务' : '新建任务'"
      width="520px"
    >
      <el-form :model="form" :rules="rules" ref="formRef" label-width="90px">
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
          <el-select v-model="form.taskType" placeholder="请选择类型">
            <el-option label="日常" :value="1" />
            <el-option label="工作" :value="2" />
            <el-option label="学习" :value="3" />
          </el-select>
        </el-form-item>
        <el-form-item label="优先级">
          <el-select v-model="form.priority" placeholder="请选择优先级">
            <el-option label="高" :value="1" />
            <el-option label="中" :value="2" />
            <el-option label="低" :value="3" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="form.status" placeholder="请选择状态">
            <el-option label="待办" :value="0" />
            <el-option label="进行中" :value="1" />
            <el-option label="已完成" :value="2" />
          </el-select>
        </el-form-item>
        <el-form-item label="开始时间">
          <el-date-picker
            v-model="form.startTime"
            type="datetime"
            placeholder="选择开始时间"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="截止时间">
          <el-date-picker
            v-model="form.endTime"
            type="datetime"
            placeholder="选择截止时间"
            style="width: 100%"
          />
        </el-form-item>
        
        <!-- 周期性任务设置 -->
        <el-form-item label="重复设置">
          <el-switch v-model="form.isRepeat" />
          <span style="margin-left: 8px; font-size: 12px; color: #909399">
            {{ form.isRepeat ? '开启周期性任务' : '普通任务' }}
          </span>
        </el-form-item>
        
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
import { ref, reactive, onMounted, computed } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox, FormInstance, FormRules } from 'element-plus'
import {
  pageTasks,
  getTaskById,
  createTask,
  updateTask,
  updateTaskStatus,
  deleteTask,
} from '@/api/task'
import {
  executeBatchOperation,
  calculateProgress,
  type BatchOperationProgress,
} from '@/utils/batchOperation'

const route = useRoute()

const loading = ref(false)
const tableData = ref<any[]>([])
const pageNum = ref(1)
const pageSize = ref(10)
const total = ref(0)
const selectedTasks = ref<any[]>([])

// 批量操作相关状态
const batchProcessing = ref(false)
const batchProgressVisible = ref(false)
const batchOperationTitle = ref('')
const batchProgress = ref<BatchOperationProgress>({
  total: 0,
  completed: 0,
  success: 0,
  failed: 0,
})
const batchErrors = ref<Array<{ itemName: string; error: string }>>([])
const cancelling = ref(false)
const batchCancelController = ref<{ cancel: boolean }>({ cancel: false })

const batchProgressPercentage = computed(() => calculateProgress(batchProgress.value))

const query = reactive({
  taskName: '',
  taskType: undefined as number | undefined,
  priority: undefined as number | undefined,
  status: undefined as number | undefined,
})

const dialogVisible = ref(false)
const dialogLoading = ref(false)
const isEdit = ref(false)
const formRef = ref<FormInstance>()

const form = reactive<any>({
  id: null,
  taskName: '',
  taskDesc: '',
  taskType: 1,
  priority: 2,
  status: 0,
  startTime: null,
  endTime: null,
  isRepeat: false,
  repeatType: 1, // 1-每日，2-每周，3-每月
  repeatEndType: 1, // 1-永不，2-指定日期，3-重复次数
  repeatEndDate: null,
  repeatCount: 10,
})

const rules: FormRules = {
  taskName: [{ required: true, message: '请输入任务名称', trigger: 'blur' }],
}

async function loadData() {
  loading.value = true
  try {
    const res: any = await pageTasks(
      { pageNum: pageNum.value, pageSize: pageSize.value },
      {
        ...query,
      },
    )
    // res 是分页对象：{ records, total, ... }
    tableData.value = res?.records || []
    total.value = res?.total || 0
  } catch (error: any) {
    ElMessage.error(error.message || '加载任务列表失败')
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  pageNum.value = 1
  loadData()
}

function handleReset() {
  query.taskName = ''
  query.taskType = undefined
  query.priority = undefined
  query.status = undefined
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
    taskName: '',
    taskDesc: '',
    taskType: 1,
    priority: 2,
    status: 0,
    startTime: null,
    endTime: null,
    isRepeat: false,
    repeatType: 1,
    repeatEndType: 1,
    repeatEndDate: null,
    repeatCount: 10,
  })
  dialogVisible.value = true
}

function openEditDialog(row: any) {
  isEdit.value = true
  Object.assign(form, {
    id: row.id,
    taskName: row.taskName,
    taskDesc: row.taskDesc,
    taskType: row.taskType,
    priority: row.priority,
    status: row.status,
    startTime: row.startTime,
    endTime: row.endTime,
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
        startTime: form.startTime,
        endTime: form.endTime,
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

// 批量操作
function handleSelectionChange(selection: any[]) {
  selectedTasks.value = selection
}

function clearSelection() {
  selectedTasks.value = []
  // 清除表格选择
  const table = document.querySelector('.el-table')
  if (table) {
    // 通过ref获取表格实例并清除选择
    // 这里简化处理，实际应该使用el-table的ref
  }
}

async function handleBatchComplete() {
  if (selectedTasks.value.length === 0) {
    ElMessage.warning('请先选择要操作的任务')
    return
  }
  
  try {
    await ElMessageBox.confirm(
      `确定要将 ${selectedTasks.value.length} 个任务标记为已完成吗？`,
      '批量操作',
      { type: 'warning' }
    )
    
    batchOperationTitle.value = '批量标记为已完成'
    batchProgressVisible.value = true
    batchProcessing.value = true
    batchErrors.value = []
    batchCancelController.value.cancel = false
    
    const result = await executeBatchOperation({
      items: selectedTasks.value,
      operation: async (task) => {
        if (batchCancelController.value.cancel) {
          throw new Error('操作已取消')
        }
        await updateTaskStatus(task.id, 2)
      },
      getItemId: (task) => task.id,
      getItemName: (task) => task.taskName,
      onProgress: (progress) => {
        batchProgress.value = progress
      },
      onItemComplete: (task, success, error) => {
        if (!success && error) {
          batchErrors.value.push({
            itemName: task.taskName,
            error: error.message || String(error),
          })
        }
      },
    })
    
    batchProcessing.value = false
    
    if (result.failed === 0) {
      ElMessage.success(`批量操作成功，共完成 ${result.success} 个任务`)
      clearSelection()
      loadData()
      setTimeout(() => {
        batchProgressVisible.value = false
      }, 1500)
    } else {
      ElMessage.warning(`批量操作完成，成功 ${result.success} 个，失败 ${result.failed} 个`)
      loadData()
    }
  } catch (error: any) {
    if (error !== 'cancel') {
      batchProcessing.value = false
      if (!batchCancelController.value.cancel) {
        ElMessage.error(error.message || '批量操作失败')
        batchProgressVisible.value = false
      }
    }
  }
}

async function handleBatchInProgress() {
  if (selectedTasks.value.length === 0) {
    ElMessage.warning('请先选择要操作的任务')
    return
  }
  
  try {
    await ElMessageBox.confirm(
      `确定要将 ${selectedTasks.value.length} 个任务标记为进行中吗？`,
      '批量操作',
      { type: 'warning' }
    )
    
    batchOperationTitle.value = '批量标记为进行中'
    batchProgressVisible.value = true
    batchProcessing.value = true
    batchErrors.value = []
    batchCancelController.value.cancel = false
    
    const result = await executeBatchOperation({
      items: selectedTasks.value,
      operation: async (task) => {
        if (batchCancelController.value.cancel) {
          throw new Error('操作已取消')
        }
        await updateTaskStatus(task.id, 1)
      },
      getItemId: (task) => task.id,
      getItemName: (task) => task.taskName,
      onProgress: (progress) => {
        batchProgress.value = progress
      },
      onItemComplete: (task, success, error) => {
        if (!success && error) {
          batchErrors.value.push({
            itemName: task.taskName,
            error: error.message || String(error),
          })
        }
      },
    })
    
    batchProcessing.value = false
    
    if (result.failed === 0) {
      ElMessage.success(`批量操作成功，共完成 ${result.success} 个任务`)
      clearSelection()
      loadData()
      setTimeout(() => {
        batchProgressVisible.value = false
      }, 1500)
    } else {
      ElMessage.warning(`批量操作完成，成功 ${result.success} 个，失败 ${result.failed} 个`)
      loadData()
    }
  } catch (error: any) {
    if (error !== 'cancel') {
      batchProcessing.value = false
      if (!batchCancelController.value.cancel) {
        ElMessage.error(error.message || '批量操作失败')
        batchProgressVisible.value = false
      }
    }
  }
}

async function handleBatchDelete() {
  if (selectedTasks.value.length === 0) {
    ElMessage.warning('请先选择要删除的任务')
    return
  }
  
  try {
    await ElMessageBox.confirm(
      `确定要删除 ${selectedTasks.value.length} 个任务吗？此操作不可恢复！`,
      '批量删除',
      { type: 'warning' }
    )
    
    batchOperationTitle.value = '批量删除任务'
    batchProgressVisible.value = true
    batchProcessing.value = true
    batchErrors.value = []
    batchCancelController.value.cancel = false
    
    const result = await executeBatchOperation({
      items: selectedTasks.value,
      operation: async (task) => {
        if (batchCancelController.value.cancel) {
          throw new Error('操作已取消')
        }
        await deleteTask(task.id)
      },
      getItemId: (task) => task.id,
      getItemName: (task) => task.taskName,
      onProgress: (progress) => {
        batchProgress.value = progress
      },
      onItemComplete: (task, success, error) => {
        if (!success && error) {
          batchErrors.value.push({
            itemName: task.taskName,
            error: error.message || String(error),
          })
        }
      },
    })
    
    batchProcessing.value = false
    
    if (result.failed === 0) {
      ElMessage.success(`批量删除成功，共删除 ${result.success} 个任务`)
      clearSelection()
      loadData()
      setTimeout(() => {
        batchProgressVisible.value = false
      }, 1500)
    } else {
      ElMessage.warning(`批量删除完成，成功 ${result.success} 个，失败 ${result.failed} 个`)
      loadData()
    }
  } catch (error: any) {
    if (error !== 'cancel') {
      batchProcessing.value = false
      if (!batchCancelController.value.cancel) {
        ElMessage.error(error.message || '批量删除失败')
        batchProgressVisible.value = false
      }
    }
  }
}

function handleCancelBatch() {
  cancelling.value = true
  batchCancelController.value.cancel = true
  ElMessage.info('正在取消操作...')
  setTimeout(() => {
    batchProcessing.value = false
    batchProgressVisible.value = false
    cancelling.value = false
    ElMessage.warning('操作已取消')
  }, 500)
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
.task-list-page {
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

.filter-bar {
  margin-top: 12px;
}

.pagination-bar {
  margin-top: 16px;
  display: flex;
  justify-content: flex-end;
}

.text-muted {
  color: #c0c4cc;
}

.batch-toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 16px;
  background: #f5f7fa;
  border: 1px solid #e4e7ed;
  border-radius: 4px;
  margin-bottom: 16px;
}

.batch-info {
  font-size: 14px;
  color: #606266;
  font-weight: 500;
}

.batch-progress-content {
  padding: 8px 0;
}

.progress-info {
  margin-bottom: 20px;
}

.progress-title {
  font-size: 16px;
  font-weight: 500;
  color: #303133;
  margin: 0 0 8px 0;
}

.current-item {
  font-size: 14px;
  color: #909399;
  margin: 0;
}

.progress-stats {
  display: flex;
  justify-content: space-around;
  margin-top: 20px;
  padding: 16px;
  background: #f5f7fa;
  border-radius: 8px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
}

.stat-label {
  font-size: 12px;
  color: #909399;
}

.stat-value {
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}

.stat-item.success .stat-value {
  color: #67c23a;
}

.stat-item.error .stat-value {
  color: #f56c6c;
}

.error-list {
  margin-top: 20px;
}

.error-items {
  margin: 8px 0 0 0;
  padding-left: 20px;
  font-size: 13px;
  color: #f56c6c;
}

.error-items li {
  margin: 4px 0;
}
</style>

