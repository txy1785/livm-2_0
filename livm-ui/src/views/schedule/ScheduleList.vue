<template>
  <div class="schedule-list-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <div class="left">
            <h2>日程列表</h2>
          </div>
          <div class="right">
            <el-button type="primary" @click="openCreateDialog">
              新建日程
            </el-button>
          </div>
        </div>
        <div class="filter-bar">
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
      </template>

      <el-table
        v-loading="loading"
        :data="tableData"
        border
        style="width: 100%"
      >
        <el-table-column prop="title" label="标题" min-width="180" show-overflow-tooltip />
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
import { ref, reactive, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import {
  listSchedules,
  getScheduleById,
  createSchedule,
  updateSchedule,
  deleteSchedule,
} from '@/api/schedule'

const route = useRoute()

const loading = ref(false)
const tableData = ref<any[]>([])
const pageNum = ref(1)
const pageSize = ref(10)
const total = ref(0)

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

// 格式化日期时间为 ISO 字符串
function formatDateTimeForApi(date: Date | string | null): string | null {
  if (!date) return null
  if (typeof date === 'string') {
    // 如果已经是字符串，检查格式
    if (date.includes('T')) {
      return date
    }
    // 如果不是ISO格式，尝试转换
    return new Date(date).toISOString()
  }
  if (date instanceof Date) {
    return date.toISOString()
  }
  return null
}

async function handleSubmit() {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (!valid) return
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
    } catch (error: any) {
      ElMessage.error(error.message || '保存失败')
    } finally {
      dialogLoading.value = false
    }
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
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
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
.schedule-list-page {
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
</style>
