<template>
  <div class="task-list-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <div class="left">
            <h2>任务列表</h2>
          </div>
          <div class="right">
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

      <el-table
        v-loading="loading"
        :data="tableData"
        border
        style="width: 100%"
      >
        <el-table-column prop="taskName" label="任务名称" min-width="180" show-overflow-tooltip />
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
import { ref, reactive, onMounted } from 'vue'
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

const route = useRoute()

const loading = ref(false)
const tableData = ref<any[]>([])
const pageNum = ref(1)
const pageSize = ref(10)
const total = ref(0)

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
  })
  dialogVisible.value = true
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    dialogLoading.value = true
    try {
      if (isEdit.value && form.id) {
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
        ElMessage.success('更新成功')
      } else {
        await createTask({
          taskName: form.taskName,
          taskDesc: form.taskDesc,
          taskType: form.taskType,
          priority: form.priority,
          status: form.status,
          startTime: form.startTime,
          endTime: form.endTime,
        })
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
</style>

