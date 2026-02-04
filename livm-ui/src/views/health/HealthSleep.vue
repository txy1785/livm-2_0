<template>
  <div class="health-sleep-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <div class="page-header-left">
            <h2>作息记录</h2>
            <el-link type="primary" :underline="false" @click="goExercisePage">
              去运动记录 &gt;
            </el-link>
          </div>
          <el-button type="primary" @click="openCreateDialog">
            <el-icon><Plus /></el-icon>
            新建记录
          </el-button>
        </div>

        <!-- 筛选栏 -->
        <div class="filter-bar">
          <el-form :inline="true" :model="query">
            <el-form-item label="日期范围">
              <el-date-picker
                v-model="dateRange"
                type="daterange"
                range-separator="至"
                start-placeholder="开始日期"
                end-placeholder="结束日期"
                format="YYYY-MM-DD"
                value-format="YYYY-MM-DD"
                :disabled-date="disableFutureDate"
                style="width: 240px"
              />
            </el-form-item>

            <el-form-item>
              <el-button type="primary" @click="handleSearch">查询</el-button>
              <el-button @click="handleReset">重置</el-button>
            </el-form-item>

            <el-form-item label="快捷范围">
              <el-button-group>
                <el-button size="small" @click="quickRange(3)">最近 3 天</el-button>
                <el-button size="small" @click="quickRange(7)">最近 7 天</el-button>
                <el-button size="small" @click="quickRange(30)">最近 30 天</el-button>
                <el-button size="small" @click="showLatestRecord">最近一次</el-button>
              </el-button-group>
            </el-form-item>
          </el-form>
        </div>

        <!-- 统计卡片 -->
        <div class="stats-cards">
          <el-card shadow="hover" class="stat-card">
            <div class="stat-content">
              <div class="stat-label">平均睡眠时长</div>
              <div class="stat-value">
                {{ formatDuration(stats.averageSleepDuration) }}
              </div>
            </div>
          </el-card>

          <el-card shadow="hover" class="stat-card">
            <div class="stat-content">
              <div class="stat-label">记录数量</div>
              <div class="stat-value">{{ total || stats.sleepRecordCount }}</div>
            </div>
          </el-card>
        </div>
      </template>

      <!-- 睡眠记录列表表格 -->
      <el-table
        v-loading="loading"
        :data="tableData"
        border
        style="width: 100%"
      >
        <el-table-column prop="sleepDate" label="日期" width="120" />

        <el-table-column prop="bedtime" label="入睡时间" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.bedtime) }}
          </template>
        </el-table-column>

        <el-table-column prop="wakeTime" label="起床时间" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.wakeTime) }}
          </template>
        </el-table-column>

        <el-table-column prop="sleepDuration" label="睡眠时长" width="120">
          <template #default="{ row }">
            <span class="duration-text">{{ formatDuration(row.sleepDuration) }}</span>
          </template>
        </el-table-column>

        <el-table-column prop="qualityScore" label="质量评分" width="100">
          <template #default="{ row }">
            <el-rate
              v-if="row.qualityScore"
              :model-value="row.qualityScore"
              disabled
              :max="5"
              size="small"
            />
            <span v-else class="text-muted">未评分</span>
          </template>
        </el-table-column>

        <el-table-column prop="remark" label="备注" min-width="200" show-overflow-tooltip />

        <el-table-column prop="createTime" label="创建时间" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.createTime) }}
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

      <!-- 分页 -->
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

    <!-- 新建/编辑睡眠记录对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑睡眠记录' : '新建睡眠记录'"
      width="520px"
    >
      <el-form
        :model="form"
        :rules="rules"
        ref="formRef"
        label-width="100px"
      >
        <el-form-item label="睡眠日期" prop="sleepDate">
          <el-date-picker
            v-model="form.sleepDate"
            type="date"
            placeholder="选择日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            :disabled-date="disableFutureDate"
            style="width: 100%"
          />
        </el-form-item>

        <el-form-item label="入睡时间" prop="bedtime">
          <el-date-picker
            v-model="form.bedtime"
            type="datetime"
            placeholder="选择入睡时间"
            :disabled-date="disableFutureDate"
            style="width: 100%"
          />
        </el-form-item>

        <el-form-item label="起床时间" prop="wakeTime">
          <el-date-picker
            v-model="form.wakeTime"
            type="datetime"
            placeholder="选择起床时间"
            :disabled-date="disableFutureDate"
            style="width: 100%"
          />
        </el-form-item>

        <el-form-item label="质量评分">
          <el-rate
            v-model="form.qualityScore"
            :max="5"
            show-score
          />
        </el-form-item>

        <el-form-item label="备注">
          <el-input
            v-model="form.remark"
            type="textarea"
            :rows="3"
            placeholder="请输入备注（可选）"
            maxlength="500"
            show-word-limit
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
import { ref, reactive, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import type { HealthSleep, HealthSleepCreateDTO, HealthSleepUpdateDTO } from '@/api/health/sleep'
import {
  pageSleepRecords,
  createSleepRecord,
  updateSleepRecord,
  deleteSleepRecord,
  getAverageSleepDuration,
  countSleepRecords,
} from '@/api/health/sleep'

// ========== 响应式数据 ==========

const DEFAULT_PAGE_SIZE = 10

const router = useRouter()

const loading = ref(false)
const tableData = ref<HealthSleep[]>([])
const pageNum = ref(1)
const pageSize = ref(DEFAULT_PAGE_SIZE)
const total = ref(0)

const dialogVisible = ref(false)
const dialogLoading = ref(false)
const isEdit = ref(false)
const formRef = ref<FormInstance>()

// 查询条件
const query = reactive({
  startDate: undefined as string | undefined,
  endDate: undefined as string | undefined,
})

// 日期范围（用于日期选择器）
const dateRange = ref<[string, string] | null>(null)

// 统计数据
const stats = reactive({
  averageSleepDuration: 0,
  sleepRecordCount: 0,
})

// 表单数据
const form = reactive<HealthSleepCreateDTO & { id?: number }>({
  sleepDate: '',
  bedtime: '',
  wakeTime: '',
  qualityScore: undefined,
  remark: '',
})

// 表单验证规则
const rules: FormRules = {
  sleepDate: [{ required: true, message: '请选择睡眠日期', trigger: 'change' }],
  bedtime: [{ required: true, message: '请选择入睡时间', trigger: 'change' }],
  wakeTime: [{ required: true, message: '请选择起床时间', trigger: 'change' }],
}

// ========== 方法 ==========

/**
 * 处理日期范围变化
 */
watch(dateRange, (newVal) => {
  if (newVal && newVal.length === 2) {
    query.startDate = newVal[0]
    query.endDate = newVal[1]
  } else {
    query.startDate = undefined
    query.endDate = undefined
  }
})

/**
 * 加载睡眠记录列表
 */
async function loadSleepRecords() {
  loading.value = true
  try {
    const res: any = await pageSleepRecords({
      pageNum: pageNum.value,
      pageSize: pageSize.value,
      startDate: query.startDate,
      endDate: query.endDate,
    })

    tableData.value = res?.records || []
    total.value = res?.total || 0
  } catch (error: any) {
    ElMessage.error(error.message || '加载睡眠记录列表失败')
    tableData.value = []
    total.value = 0
  } finally {
    loading.value = false
  }
}

/**
 * 加载统计数据
 */
async function loadStats() {
  try {
    const [average, count] = await Promise.all([
      getAverageSleepDuration(query.startDate, query.endDate),
      countSleepRecords(query.startDate, query.endDate),
    ])

    stats.averageSleepDuration = average || 0
    stats.sleepRecordCount = count || 0
  } catch (error) {
    console.error('加载统计数据失败', error)
  }
}

/**
 * 查询
 */
function handleSearch() {
  pageNum.value = 1
  loadSleepRecords()
  loadStats()
}

/**
 * 重置
 */
function handleReset() {
  query.startDate = undefined
  query.endDate = undefined
  dateRange.value = null
  pageSize.value = DEFAULT_PAGE_SIZE
  pageNum.value = 1
  loadSleepRecords()
  loadStats()
}

/**
 * 快捷日期范围：最近 N 天
 */
function quickRange(days: number) {
  const end = new Date()
  const start = new Date()
  // 最近 N 天：包含今天，因此从今天往前推 (days - 1) 天
  start.setDate(end.getDate() - (days - 1))

  const startStr = formatDateForQuery(start)
  const endStr = formatDateForQuery(end)

  dateRange.value = [startStr, endStr]
  query.startDate = startStr
  query.endDate = endStr

  pageSize.value = DEFAULT_PAGE_SIZE
  pageNum.value = 1
  loadSleepRecords()
  loadStats()
}

/**
 * 只看最近一次作息记录
 * 说明：通过将 pageSize 设置为 1，并清空日期范围，获取最新一条记录
 */
function showLatestRecord() {
  dateRange.value = null
  query.startDate = undefined
  query.endDate = undefined

  pageNum.value = 1
  pageSize.value = 1
  loadSleepRecords()
  // 统计保持使用全部范围，更符合“最近一次”只看记录本身的预期
}

/**
 * 分页变化
 */
function handlePageChange(page: number) {
  pageNum.value = page
  loadSleepRecords()
}

/**
 * 打开新建对话框
 */
function openCreateDialog() {
  isEdit.value = false
  resetForm()
  dialogVisible.value = true
}

/**
 * 打开编辑对话框
 */
function openEditDialog(row: HealthSleep) {
  isEdit.value = true
  form.id = row.id
  form.sleepDate = row.sleepDate
  form.bedtime = row.bedtime
  form.wakeTime = row.wakeTime
  form.qualityScore = row.qualityScore
  form.remark = row.remark || ''
  dialogVisible.value = true
}

/**
 * 重置表单
 */
function resetForm() {
  form.id = undefined
  form.sleepDate = new Date().toISOString().split('T')[0] // 默认今天
  form.bedtime = ''
  form.wakeTime = ''
  form.qualityScore = undefined
  form.remark = ''
  formRef.value?.clearValidate()
}

/**
 * 提交表单
 */
async function handleSubmit() {
  if (!formRef.value) return

  await formRef.value.validate(async (valid) => {
    if (!valid) return

    dialogLoading.value = true
    try {
      // 格式化日期时间
      const submitData: HealthSleepCreateDTO | HealthSleepUpdateDTO = {
        sleepDate: form.sleepDate,
        bedtime: formatDateTimeForApi(form.bedtime),
        wakeTime: formatDateTimeForApi(form.wakeTime),
        qualityScore: form.qualityScore,
        remark: form.remark,
      }

      if (isEdit.value && form.id) {
        await updateSleepRecord(form.id, submitData as HealthSleepUpdateDTO)
        ElMessage.success('更新成功')
      } else {
        await createSleepRecord(submitData as HealthSleepCreateDTO)
        ElMessage.success('创建成功')
      }

      dialogVisible.value = false
      loadSleepRecords()
      loadStats()
    } catch (error: any) {
      ElMessage.error(error.message || '保存失败')
    } finally {
      dialogLoading.value = false
    }
  })
}

/**
 * 删除睡眠记录
 */
async function handleDelete(row: HealthSleep) {
  try {
    await ElMessageBox.confirm('确定要删除这条睡眠记录吗？', '提示', {
      type: 'warning',
    })

    await deleteSleepRecord(row.id)
    ElMessage.success('删除成功')
    loadSleepRecords()
    loadStats()
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
  }
}

/**
 * 跳转到运动记录页面
 */
function goExercisePage() {
  router.push('/health/exercise')
}

/**
 * 格式化日期时间为 ISO 字符串
 */
function formatDateTimeForApi(date: Date | string | null): string {
  if (!date) return ''
  if (typeof date === 'string') {
    return date
  }
  if (date instanceof Date) {
    return date.toISOString()
  }
  return ''
}

/**
 * 格式化时长（分钟转小时分钟）
 */
function formatDuration(minutes: number): string {
  if (!minutes || minutes === 0) return '0分钟'

  const hours = Math.floor(minutes / 60)
  const mins = minutes % 60

  if (hours === 0) {
    return `${mins}分钟`
  }
  if (mins === 0) {
    return `${hours}小时`
  }
  return `${hours}小时${mins}分钟`
}

/**
 * 格式化日期时间
 */
function formatDateTime(dateTime: string): string {
  if (!dateTime) return ''
  const date = new Date(dateTime)
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  const hours = String(date.getHours()).padStart(2, '0')
  const minutes = String(date.getMinutes()).padStart(2, '0')
  return `${year}-${month}-${day} ${hours}:${minutes}`
}

/**
 * 禁用未来日期（不允许选择超过今天）
 */
const todayEnd = (() => {
  const d = new Date()
  d.setHours(23, 59, 59, 999)
  return d
})()

function disableFutureDate(time: Date) {
  return time.getTime() > todayEnd.getTime()
}

/**
 * 将 Date 转成 YYYY-MM-DD，用于查询参数
 */
function formatDateForQuery(date: Date): string {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

// ========== 生命周期 ==========

onMounted(() => {
  loadSleepRecords()
  loadStats()
})
</script>

<style scoped>
.health-sleep-page {
  padding: 20px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.page-header h2 {
  margin: 0;
  font-size: 20px;
  color: #303133;
}

.page-header-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.filter-bar {
  margin-top: 16px;
}

.stats-cards {
  display: flex;
  gap: 16px;
  margin-top: 16px;
}

.stat-card {
  flex: 1;
  text-align: center;
}

.stat-content {
  padding: 10px 0;
}

.stat-label {
  font-size: 14px;
  color: #909399;
  margin-bottom: 8px;
}

.stat-value {
  font-size: 24px;
  font-weight: 600;
  color: #409eff;
}

.pagination-bar {
  margin-top: 16px;
  display: flex;
  justify-content: flex-end;
}

.duration-text {
  font-weight: 600;
  color: #67c23a;
}

.text-muted {
  color: #c0c4cc;
}
</style>

