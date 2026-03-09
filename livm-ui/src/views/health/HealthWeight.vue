<template>
  <div class="health-weight-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <div class="page-header-left">
            <h2>体重记录</h2>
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
                <el-button size="small" @click="quickRange(7)">最近 7 天</el-button>
                <el-button size="small" @click="quickRange(30)">最近 30 天</el-button>
                <el-button size="small" @click="quickRange(90)">最近 90 天</el-button>
              </el-button-group>
            </el-form-item>
          </el-form>
        </div>

        <!-- 统计卡片 -->
        <div class="stats-cards">
          <el-card shadow="hover" class="stat-card">
            <div class="stat-content">
              <div class="stat-label">最新体重</div>
              <div class="stat-value">
                {{ latestWeight ? `${latestWeight} kg` : '暂无' }}
              </div>
            </div>
          </el-card>

          <el-card shadow="hover" class="stat-card">
            <div class="stat-content">
              <div class="stat-label">平均体重</div>
              <div class="stat-value">
                {{ averageWeight ? `${averageWeight} kg` : '暂无' }}
              </div>
            </div>
          </el-card>

          <el-card shadow="hover" class="stat-card">
            <div class="stat-content">
              <div class="stat-label">记录数量</div>
              <div class="stat-value">{{ total }}</div>
            </div>
          </el-card>
        </div>
      </template>

      <!-- 体重趋势图 -->
      <div v-if="chartData.length > 0" class="chart-container">
        <div ref="chartRef" style="width: 100%; height: 300px"></div>
      </div>

      <!-- 体重记录列表表格 -->
      <el-table
        v-loading="loading"
        :data="tableData"
        border
        style="width: 100%"
      >
        <el-table-column prop="recordDate" label="日期" width="120" />
        <el-table-column prop="weight" label="体重(kg)" width="120">
          <template #default="{ row }">
            <span class="weight-text">{{ row.weight }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="bodyFatRate" label="体脂率(%)" width="120">
          <template #default="{ row }">
            {{ row.bodyFatRate || '-' }}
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
      <div class="pagination-bar" v-if="total > 0">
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

    <!-- 新建/编辑对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑体重记录' : '新建体重记录'"
      width="500px"
    >
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="记录日期" prop="recordDate">
          <el-date-picker
            v-model="form.recordDate"
            type="date"
            placeholder="选择日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            :disabled-date="disableFutureDate"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="体重(kg)" prop="weight">
          <el-input-number
            v-model="form.weight"
            :precision="1"
            :step="0.1"
            :min="20"
            :max="200"
            style="width: 100%"
            placeholder="请输入体重"
          />
        </el-form-item>
        <el-form-item label="体脂率(%)">
          <el-input-number
            v-model="form.bodyFatRate"
            :precision="1"
            :step="0.1"
            :min="0"
            :max="100"
            style="width: 100%"
            placeholder="请输入体脂率（可选）"
          />
        </el-form-item>
        <el-form-item label="备注">
          <el-input
            v-model="form.remark"
            type="textarea"
            :rows="3"
            placeholder="请输入备注（可选）"
            maxlength="200"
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
import { ref, reactive, onMounted, watch, nextTick } from 'vue'
import { ElMessage, ElMessageBox, FormInstance, FormRules } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import * as echarts from 'echarts'
import type {
  HealthWeight,
  HealthWeightCreateDTO,
  HealthWeightUpdateDTO,
} from '@/api/health/weight'
import {
  pageWeightRecords,
  createWeightRecord,
  updateWeightRecord,
  deleteWeightRecord,
  getLatestWeight,
  getAverageWeight,
  getWeightTrend,
} from '@/api/health/weight'

const loading = ref(false)
const tableData = ref<HealthWeight[]>([])
const pageNum = ref(1)
const pageSize = ref(10)
const total = ref(0)
const latestWeight = ref<number | null>(null)
const averageWeight = ref<number | null>(null)
const chartData = ref<Array<{ date: string; weight: number }>>([])
const chartRef = ref<HTMLElement>()
let chartInstance: echarts.ECharts | null = null

const query = reactive({
  startDate: undefined as string | undefined,
  endDate: undefined as string | undefined,
})

const dateRange = ref<[string, string] | null>(null)

const dialogVisible = ref(false)
const dialogLoading = ref(false)
const isEdit = ref(false)
const formRef = ref<FormInstance>()

const form = reactive<HealthWeightCreateDTO & { id?: number }>({
  id: undefined,
  recordDate: new Date().toISOString().split('T')[0],
  weight: 0,
  bodyFatRate: undefined,
  remark: '',
})

const rules: FormRules = {
  recordDate: [{ required: true, message: '请选择记录日期', trigger: 'change' }],
  weight: [
    { required: true, message: '请输入体重', trigger: 'blur' },
    { type: 'number', min: 20, max: 200, message: '体重应在20-200kg之间', trigger: 'blur' },
  ],
}

// 监听日期范围变化
watch(dateRange, (val) => {
  if (val) {
    query.startDate = val[0]
    query.endDate = val[1]
  } else {
    query.startDate = undefined
    query.endDate = undefined
  }
})

async function loadData() {
  loading.value = true
  try {
    const res: any = await pageWeightRecords(
      pageNum.value,
      pageSize.value,
      query.startDate,
      query.endDate,
    )
    tableData.value = res?.records || []
    total.value = res?.total || 0

    // 加载统计数据
    await loadStats()

    // 加载趋势数据
    await loadTrend()
  } catch (error: any) {
    ElMessage.error(error.message || '加载体重记录失败')
  } finally {
    loading.value = false
  }
}

async function loadStats() {
  try {
    const [latest, average] = await Promise.all([
      getLatestWeight(),
      getAverageWeight(query.startDate, query.endDate),
    ])
    latestWeight.value = latest || null
    averageWeight.value = average || null
  } catch (error) {
    console.error('加载统计数据失败', error)
  }
}

async function loadTrend() {
  try {
    const trend: any = await getWeightTrend(query.startDate, query.endDate)
    chartData.value = Object.entries(trend || {}).map(([date, weight]) => ({
      date,
      weight: Number(weight),
    }))

    // 渲染图表
    await nextTick()
    renderChart()
  } catch (error) {
    console.error('加载趋势数据失败', error)
  }
}

function renderChart() {
  if (!chartRef.value || chartData.value.length === 0) return

  if (!chartInstance) {
    chartInstance = echarts.init(chartRef.value)
  }

  const option = {
    title: {
      text: '体重变化趋势',
      left: 'center',
    },
    tooltip: {
      trigger: 'axis',
      formatter: (params: any) => {
        const param = params[0]
        return `${param.name}<br/>${param.seriesName}: ${param.value} kg`
      },
    },
    xAxis: {
      type: 'category',
      data: chartData.value.map((item) => item.date),
    },
    yAxis: {
      type: 'value',
      name: '体重(kg)',
    },
    series: [
      {
        name: '体重',
        type: 'line',
        data: chartData.value.map((item) => item.weight),
        smooth: true,
        itemStyle: {
          color: '#409eff',
        },
        areaStyle: {
          color: {
            type: 'linear',
            x: 0,
            y: 0,
            x2: 0,
            y2: 1,
            colorStops: [
              { offset: 0, color: 'rgba(64, 158, 255, 0.3)' },
              { offset: 1, color: 'rgba(64, 158, 255, 0.1)' },
            ],
          },
        },
      },
    ],
  }

  chartInstance.setOption(option)
}

function handleSearch() {
  pageNum.value = 1
  loadData()
}

function handleReset() {
  dateRange.value = null
  query.startDate = undefined
  query.endDate = undefined
  pageNum.value = 1
  loadData()
}

function quickRange(days: number) {
  const end = new Date()
  const start = new Date()
  start.setDate(start.getDate() - days)
  dateRange.value = [
    start.toISOString().split('T')[0],
    end.toISOString().split('T')[0],
  ]
  handleSearch()
}

function disableFutureDate(date: Date) {
  return date > new Date()
}

function handlePageChange(page: number) {
  pageNum.value = page
  loadData()
}

function openCreateDialog() {
  isEdit.value = false
  Object.assign(form, {
    id: undefined,
    recordDate: new Date().toISOString().split('T')[0],
    weight: 0,
    bodyFatRate: undefined,
    remark: '',
  })
  formRef.value?.clearValidate()
  dialogVisible.value = true
}

function openEditDialog(row: HealthWeight) {
  isEdit.value = true
  Object.assign(form, {
    id: row.id,
    recordDate: row.recordDate,
    weight: Number(row.weight),
    bodyFatRate: row.bodyFatRate ? Number(row.bodyFatRate) : undefined,
    remark: row.remark || '',
  })
  formRef.value?.clearValidate()
  dialogVisible.value = true
}

async function handleSubmit() {
  if (!formRef.value) return

  await formRef.value.validate(async (valid) => {
    if (!valid) return

    dialogLoading.value = true
    try {
      if (isEdit.value && form.id) {
        const updateData: HealthWeightUpdateDTO = {
          recordDate: form.recordDate!,
          weight: form.weight!,
          bodyFatRate: form.bodyFatRate,
          remark: form.remark,
        }
        await updateWeightRecord(form.id, updateData)
        ElMessage.success('更新成功')
      } else {
        const createData: HealthWeightCreateDTO = {
          recordDate: form.recordDate!,
          weight: form.weight!,
          bodyFatRate: form.bodyFatRate,
          remark: form.remark,
        }
        await createWeightRecord(createData)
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

async function handleDelete(row: HealthWeight) {
  try {
    await ElMessageBox.confirm(`确定要删除 ${row.recordDate} 的体重记录吗？`, '提示', {
      type: 'warning',
    })

    await deleteWeightRecord(row.id)
    ElMessage.success('删除成功')
    loadData()
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
  }
}

function formatDateTime(dateTime: string): string {
  if (!dateTime) return ''
  const date = new Date(dateTime)
  return date.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  })
}

onMounted(() => {
  loadData()
})
</script>

<style scoped>
.health-weight-page { padding: 4px; }
.health-weight-page :deep(.el-card){ border-radius:14px; border:1px solid #e5e7eb; }

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.page-header-left h2 {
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
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 16px;
  margin-top: 16px;
}

.stat-card {
  border-radius: 8px;
}

.stat-content {
  text-align: center;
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

.chart-container {
  margin: 20px 0;
  padding: 20px;
  background: #f5f7fa;
  border-radius: 8px;
}

.weight-text {
  font-weight: 600;
  color: #409eff;
}

.pagination-bar {
  margin-top: 20px;
  display: flex;
  justify-content: flex-end;
}
</style>
