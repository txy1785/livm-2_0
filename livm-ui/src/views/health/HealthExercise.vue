<template>
  <div class="health-exercise-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <h2>运动记录</h2>
          <el-button type="primary" @click="openCreateDialog">
            <el-icon><Plus /></el-icon>
            新建记录
          </el-button>
        </div>

        <!-- 筛选栏 -->
        <div class="filter-bar">
          <el-form :inline="true" :model="query">
            <el-form-item label="运动类型">
              <el-select
                v-model="query.exerciseTypeId"
                placeholder="全部类型"
                clearable
                style="width: 150px"
              >
                <el-option
                  v-for="type in exerciseTypeList"
                  :key="type.id"
                  :label="type.typeName"
                  :value="type.id"
                />
              </el-select>
            </el-form-item>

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
              <div class="stat-label">总运动时长</div>
              <div class="stat-value">
                {{ formatDuration(stats.totalExerciseDuration) }}
              </div>
            </div>
          </el-card>

          <el-card shadow="hover" class="stat-card">
            <div class="stat-content">
              <div class="stat-label">总消耗卡路里</div>
              <div class="stat-value">{{ stats.totalCalories || 0 }}</div>
            </div>
          </el-card>
        </div>
      </template>

      <!-- 运动记录列表表格 -->
      <el-table
        v-loading="loading"
        :data="tableData"
        border
        style="width: 100%"
      >
        <el-table-column prop="exerciseDate" label="日期" width="120" />

        <el-table-column prop="exerciseTypeName" label="运动类型" width="120" />

        <el-table-column prop="duration" label="时长" width="100">
          <template #default="{ row }">
            <span v-if="row.duration">{{ formatDuration(row.duration) }}</span>
            <span v-else class="text-muted">-</span>
          </template>
        </el-table-column>

        <el-table-column prop="distance" label="距离" width="100">
          <template #default="{ row }">
            <span v-if="row.distance">{{ row.distance }}公里</span>
            <span v-else class="text-muted">-</span>
          </template>
        </el-table-column>

        <el-table-column prop="calories" label="卡路里" width="100">
          <template #default="{ row }">
            <span v-if="row.calories">{{ row.calories }}kcal</span>
            <span v-else class="text-muted">-</span>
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

    <!-- 新建/编辑运动记录对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑运动记录' : '新建运动记录'"
      width="600px"
    >
      <el-form
        :model="form"
        :rules="rules"
        ref="formRef"
        label-width="100px"
      >
        <el-form-item label="运动类型" prop="exerciseTypeId">
          <el-select
            v-model="form.exerciseTypeId"
            placeholder="请选择运动类型"
            style="width: 100%"
          >
            <el-option
              v-for="type in exerciseTypeList"
              :key="type.id"
              :label="type.typeName"
              :value="type.id"
            />
          </el-select>
        </el-form-item>

        <el-form-item label="运动日期" prop="exerciseDate">
          <el-date-picker
            v-model="form.exerciseDate"
            type="date"
            placeholder="选择日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            :disabled-date="disableFutureDate"
            style="width: 100%"
          />
        </el-form-item>

        <el-form-item label="开始时间">
          <el-date-picker
            v-model="form.startTime"
            type="datetime"
            placeholder="选择开始时间（可选）"
            :disabled-date="disableFutureDate"
            style="width: 100%"
          />
        </el-form-item>

        <el-form-item label="结束时间">
          <el-date-picker
            v-model="form.endTime"
            type="datetime"
            placeholder="选择结束时间（可选）"
            :disabled-date="disableFutureDate"
            style="width: 100%"
          />
        </el-form-item>

        <el-form-item label="运动时长">
          <el-input-number
            v-model="form.duration"
            :precision="0"
            :step="1"
            :min="1"
            style="width: 100%"
            placeholder="请输入运动时长（分钟）"
          />
          <div class="form-tip">
            如果填写了开始和结束时间，时长会自动计算
          </div>
        </el-form-item>

        <el-form-item label="运动距离">
          <el-input-number
            v-model="form.distance"
            :precision="2"
            :step="0.1"
            :min="0"
            style="width: 100%"
            placeholder="请输入运动距离（公里）"
          />
        </el-form-item>

        <el-form-item label="消耗卡路里">
          <el-input-number
            v-model="form.calories"
            :precision="0"
            :step="1"
            :min="0"
            style="width: 100%"
            placeholder="请输入消耗卡路里"
          />
        </el-form-item>

        <el-form-item label="平均心率">
          <el-input-number
            v-model="form.heartRateAvg"
            :precision="0"
            :step="1"
            :min="0"
            style="width: 100%"
            placeholder="请输入平均心率（可选）"
          />
        </el-form-item>

        <el-form-item label="最大心率">
          <el-input-number
            v-model="form.heartRateMax"
            :precision="0"
            :step="1"
            :min="0"
            style="width: 100%"
            placeholder="请输入最大心率（可选）"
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
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import type {
  HealthExercise,
  HealthExerciseCreateDTO,
  HealthExerciseUpdateDTO,
} from '@/api/health/exercise'
import type { HealthExerciseType } from '@/api/health/exerciseType'
import {
  pageExerciseRecords,
  createExerciseRecord,
  updateExerciseRecord,
  deleteExerciseRecord,
  getTotalExerciseDuration,
  getTotalCalories,
} from '@/api/health/exercise'
import { listExerciseTypes } from '@/api/health/exerciseType'

// ========== 响应式数据 ==========

const DEFAULT_PAGE_SIZE = 10

const loading = ref(false)
const tableData = ref<any[]>([])
const pageNum = ref(1)
const pageSize = ref(DEFAULT_PAGE_SIZE)
const total = ref(0)

const exerciseTypeList = ref<HealthExerciseType[]>([])

const dialogVisible = ref(false)
const dialogLoading = ref(false)
const isEdit = ref(false)
const formRef = ref<FormInstance>()

// 查询条件
const query = reactive({
  exerciseTypeId: undefined as number | undefined,
  startDate: undefined as string | undefined,
  endDate: undefined as string | undefined,
})

// 日期范围（用于日期选择器）
const dateRange = ref<[string, string] | null>(null)

// 统计数据
const stats = reactive({
  totalExerciseDuration: 0,
  totalCalories: 0,
})

// 表单数据
const form = reactive<HealthExerciseCreateDTO & { id?: number }>({
  exerciseTypeId: 0,
  exerciseDate: '',
  startTime: undefined,
  endTime: undefined,
  duration: undefined,
  distance: undefined,
  calories: undefined,
  heartRateAvg: undefined,
  heartRateMax: undefined,
  routeData: undefined,
  remark: '',
})

// 表单验证规则
const rules: FormRules = {
  exerciseTypeId: [{ required: true, message: '请选择运动类型', trigger: 'change' }],
  exerciseDate: [{ required: true, message: '请选择运动日期', trigger: 'change' }],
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
 * 监听开始和结束时间变化，自动计算时长
 *
 * 为什么使用 watch？
 * - 用户填写开始和结束时间后，自动计算时长
 * - 提升用户体验，减少手动输入
 */
watch(
  [() => form.startTime, () => form.endTime],
  ([startTime, endTime]) => {
    if (startTime && endTime) {
      const start = new Date(startTime)
      const end = new Date(endTime)
      const diff = end.getTime() - start.getTime()
      const minutes = Math.floor(diff / (1000 * 60))

      if (minutes > 0) {
        form.duration = minutes
      }
    }
  },
)

/**
 * 加载运动类型列表
 */
async function loadExerciseTypes() {
  try {
    const res = await listExerciseTypes()
    exerciseTypeList.value = Array.isArray(res) ? res : []
  } catch (error: any) {
    ElMessage.error(error.message || '加载运动类型列表失败')
  }
}

/**
 * 加载运动记录列表
 */
async function loadExerciseRecords() {
  loading.value = true
  try {
    const res: any = await pageExerciseRecords({
      pageNum: pageNum.value,
      pageSize: pageSize.value,
      exerciseTypeId: query.exerciseTypeId,
      startDate: query.startDate,
      endDate: query.endDate,
    })

    tableData.value = res?.records || []
    total.value = res?.total || 0

    // 补充运动类型名称
    tableData.value = tableData.value.map((record) => {
      const type = exerciseTypeList.value.find((t) => t.id === record.exerciseTypeId)
      return {
        ...record,
        exerciseTypeName: type?.typeName || '未知类型',
      }
    })
  } catch (error: any) {
    ElMessage.error(error.message || '加载运动记录列表失败')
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
    const [duration, calories] = await Promise.all([
      getTotalExerciseDuration(query.startDate, query.endDate),
      getTotalCalories(query.startDate, query.endDate),
    ])

    stats.totalExerciseDuration = duration || 0
    stats.totalCalories = calories || 0
  } catch (error: any) {
    console.error('加载统计数据失败', error)
  }
}

/**
 * 查询
 */
function handleSearch() {
  pageNum.value = 1
  loadExerciseRecords()
  loadStats()
}

/**
 * 重置
 */
function handleReset() {
  query.exerciseTypeId = undefined
  query.startDate = undefined
  query.endDate = undefined
  dateRange.value = null
  pageSize.value = DEFAULT_PAGE_SIZE
  pageNum.value = 1
  loadExerciseRecords()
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
  loadExerciseRecords()
  loadStats()
}

/**
 * 只看最近一次运动记录
 * 说明：通过将 pageSize 设置为 1，并清空日期范围，获取最新一条记录
 */
function showLatestRecord() {
  dateRange.value = null
  query.startDate = undefined
  query.endDate = undefined

  pageNum.value = 1
  pageSize.value = 1
  loadExerciseRecords()
  // 统计保持使用全部范围，更符合“最近一次”只看记录本身的预期
}

/**
 * 分页变化
 */
function handlePageChange(page: number) {
  pageNum.value = page
  loadExerciseRecords()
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
function openEditDialog(row: HealthExercise) {
  isEdit.value = true
  form.id = row.id
  form.exerciseTypeId = row.exerciseTypeId
  form.exerciseDate = row.exerciseDate
  form.startTime = row.startTime
  form.endTime = row.endTime
  form.duration = row.duration
  form.distance = row.distance
  form.calories = row.calories
  form.heartRateAvg = row.heartRateAvg
  form.heartRateMax = row.heartRateMax
  form.routeData = row.routeData
  form.remark = row.remark || ''
  dialogVisible.value = true
}

/**
 * 重置表单
 */
function resetForm() {
  form.id = undefined
  form.exerciseTypeId = 0
  form.exerciseDate = new Date().toISOString().split('T')[0] // 默认今天
  form.startTime = undefined
  form.endTime = undefined
  form.duration = undefined
  form.distance = undefined
  form.calories = undefined
  form.heartRateAvg = undefined
  form.heartRateMax = undefined
  form.routeData = undefined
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
      // 准备提交数据（只提交有值的字段）
      const submitData: HealthExerciseCreateDTO | HealthExerciseUpdateDTO = {
        exerciseTypeId: form.exerciseTypeId,
        exerciseDate: form.exerciseDate,
        startTime: form.startTime ? formatDateTimeForApi(form.startTime) : undefined,
        endTime: form.endTime ? formatDateTimeForApi(form.endTime) : undefined,
        duration: form.duration || undefined,
        distance: form.distance || undefined,
        calories: form.calories || undefined,
        heartRateAvg: form.heartRateAvg || undefined,
        heartRateMax: form.heartRateMax || undefined,
        routeData: form.routeData || undefined,
        remark: form.remark || undefined,
      }

      if (isEdit.value && form.id) {
        await updateExerciseRecord(form.id, submitData as HealthExerciseUpdateDTO)
        ElMessage.success('更新成功')
      } else {
        await createExerciseRecord(submitData as HealthExerciseCreateDTO)
        ElMessage.success('创建成功')
      }

      dialogVisible.value = false
      loadExerciseRecords()
      loadStats()
    } catch (error: any) {
      ElMessage.error(error.message || '保存失败')
    } finally {
      dialogLoading.value = false
    }
  })
}

/**
 * 删除运动记录
 */
async function handleDelete(row: HealthExercise) {
  try {
    await ElMessageBox.confirm('确定要删除这条运动记录吗？', '提示', {
      type: 'warning',
    })

    await deleteExerciseRecord(row.id)
    ElMessage.success('删除成功')
    loadExerciseRecords()
    loadStats()
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
  }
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
 * 将 Date 转成 YYYY-MM-DD，用于查询参数
 */
function formatDateForQuery(date: Date): string {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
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

// ========== 生命周期 ==========

onMounted(async () => {
  await loadExerciseTypes()
  loadExerciseRecords()
  loadStats()
})
</script>

<style scoped>
.health-exercise-page { padding: 4px; }
.health-exercise-page :deep(.el-card){ border-radius:14px; border:1px solid #e5e7eb; }

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.page-header h2 {
  margin: 0;
  font-size: 22px;
  color: #0f172a;
}

.filter-bar {
  margin-top: 16px;
  padding: 14px 14px 0;
  border-radius: 12px;
  background: #f8fafc;
  border: 1px solid #e5e7eb;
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

.text-muted {
  color: #c0c4cc;
}

.form-tip {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
}
</style>

