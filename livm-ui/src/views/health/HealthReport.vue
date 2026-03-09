<template>
  <div class="health-report-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <h2>健康报告</h2>
        </div>

        <!-- 日期范围选择 -->
        <div class="filter-bar">
          <el-form :inline="true">
            <el-form-item label="统计时间范围">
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
                <el-button size="small" @click="quickRange(14)">最近 14 天</el-button>
                <el-button size="small" @click="quickRange(30)">最近 30 天</el-button>
                <el-button size="small" @click="quickRange(90)">最近 90 天</el-button>
                <el-button size="small" @click="showAll">全部</el-button>
              </el-button-group>
            </el-form-item>
          </el-form>
        </div>
      </template>

      <!-- 加载状态 -->
      <div v-loading="loading" class="report-content">
        <!-- 汇总数据卡片 -->
        <div class="summary-cards">
          <el-card shadow="hover" class="summary-card">
            <div class="card-content">
              <div class="card-icon sleep-icon">
                <el-icon><Moon /></el-icon>
              </div>
              <div class="card-info">
                <div class="card-label">平均睡眠时长</div>
                <div class="card-value">
                  {{ formatDuration(summary.averageSleepDuration) }}
                </div>
                <div class="card-desc">{{ summary.sleepRecordCount }} 条记录</div>
              </div>
            </div>
          </el-card>

          <el-card shadow="hover" class="summary-card">
            <div class="card-content">
              <div class="card-icon exercise-icon">
                <el-icon><Bicycle /></el-icon>
              </div>
              <div class="card-info">
                <div class="card-label">总运动时长</div>
                <div class="card-value">
                  {{ formatDuration(summary.totalExerciseDuration) }}
                </div>
                <div class="card-desc">{{ formatCalories(summary.totalCalories) }} 卡路里</div>
              </div>
            </div>
          </el-card>
        </div>

        <!-- 图表区域 -->
        <div class="charts-section">
          <!-- 睡眠时长趋势图 -->
          <el-card shadow="hover" class="chart-card">
            <template #header>
              <div class="chart-header">
                <span>睡眠时长趋势</span>
              </div>
            </template>
            <div ref="sleepChartRef" class="chart-container"></div>
          </el-card>

          <!-- 运动时长趋势图 -->
          <el-card shadow="hover" class="chart-card">
            <template #header>
              <div class="chart-header">
                <span>运动时长趋势</span>
              </div>
            </template>
            <div ref="exerciseChartRef" class="chart-container"></div>
          </el-card>

          <!-- 运动类型分布图 -->
          <el-card shadow="hover" class="chart-card">
            <template #header>
              <div class="chart-header">
                <span>运动类型分布</span>
              </div>
            </template>
            <div ref="typeChartRef" class="chart-container"></div>
          </el-card>
        </div>
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, onUnmounted, nextTick } from 'vue'
import { ElMessage } from 'element-plus'
import { Moon, Bicycle } from '@element-plus/icons-vue'
import * as echarts from 'echarts'
import type { HealthSummary } from '@/api/health/report'
import { getHealthSummary } from '@/api/health/report'
import { getSleepDurationByDate } from '@/api/health/sleep'
import { getExerciseDurationByDate, getExerciseCountByType } from '@/api/health/exercise'
import { listExerciseTypes } from '@/api/health/exerciseType'
import type { HealthExerciseType } from '@/api/health/exerciseType'

// ========== 响应式数据 ==========

const loading = ref(false)
const dateRange = ref<[string, string] | null>(null)

// 汇总数据
const summary = reactive<HealthSummary>({
  averageSleepDuration: 0,
  sleepRecordCount: 0,
  totalExerciseDuration: 0,
  totalCalories: 0,
  exerciseCountByType: {},
  startDate: '',
  endDate: '',
})

// 图表引用
const sleepChartRef = ref<HTMLDivElement>()
const exerciseChartRef = ref<HTMLDivElement>()
const typeChartRef = ref<HTMLDivElement>()

// 图表实例
let sleepChart: echarts.ECharts | null = null
let exerciseChart: echarts.ECharts | null = null
let typeChart: echarts.ECharts | null = null

// 运动类型列表（用于显示名称）
const exerciseTypeList = ref<HealthExerciseType[]>([])

// ========== 方法 ==========

/**
 * 初始化日期范围（默认本月）
 */
function initDateRange() {
  const now = new Date()
  const firstDay = new Date(now.getFullYear(), now.getMonth(), 1)
  const lastDay = new Date(now.getFullYear(), now.getMonth() + 1, 0)

  dateRange.value = [formatDate(firstDay), formatDate(lastDay)]
}

/**
 * 格式化日期为 YYYY-MM-DD
 */
function formatDate(date: Date): string {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

/**
 * 加载健康报告数据
 */
async function loadReportData() {
  const start = dateRange.value && dateRange.value.length === 2 ? dateRange.value[0] : undefined
  const end = dateRange.value && dateRange.value.length === 2 ? dateRange.value[1] : undefined

  loading.value = true
  try {
    const [summaryData, sleepData, exerciseData, typeData, typeList] = await Promise.all([
      getHealthSummary(start, end),
      getSleepDurationByDate(start ?? '', end ?? ''),
      getExerciseDurationByDate(start ?? '', end ?? ''),
      getExerciseCountByType(start, end),
      listExerciseTypes(),
    ])

    // 更新汇总数据
    Object.assign(summary, summaryData)

    // 更新运动类型列表
    exerciseTypeList.value = Array.isArray(typeList) ? typeList : []

    // 渲染图表
    await nextTick()
    renderSleepChart(sleepData)
    renderExerciseChart(exerciseData)
    renderTypeChart(typeData)
  } catch (error: any) {
    ElMessage.error(error.message || '加载健康报告数据失败')
  } finally {
    loading.value = false
  }
}

/**
 * 渲染睡眠时长趋势图
 */
function renderSleepChart(data: Record<string, number>) {
  if (!sleepChartRef.value) return

  if (!sleepChart) {
    sleepChart = echarts.init(sleepChartRef.value)
  }

  const dates = Object.keys(data).sort()
  const values = dates.map((date) => data[date])

  const option: echarts.EChartsOption = {
    tooltip: {
      trigger: 'axis',
      formatter: (params: any) => {
        const param = params[0]
        return `${param.name}<br/>睡眠时长: ${formatDuration(param.value)}`
      },
    },
    xAxis: {
      type: 'category',
      data: dates.map((date) => date.substring(5)), // 只显示月-日
    },
    yAxis: {
      type: 'value',
      name: '时长（分钟）',
    },
    series: [
      {
        name: '睡眠时长',
        type: 'line',
        data: values,
        smooth: true,
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(64, 158, 255, 0.3)' },
            { offset: 1, color: 'rgba(64, 158, 255, 0.1)' },
          ]),
        },
        itemStyle: {
          color: '#409eff',
        },
      },
    ],
    grid: {
      left: '3%',
      right: '4%',
      bottom: '3%',
      containLabel: true,
    },
  }

  sleepChart.setOption(option)
}

/**
 * 渲染运动时长趋势图
 */
function renderExerciseChart(data: Record<string, number>) {
  if (!exerciseChartRef.value) return

  if (!exerciseChart) {
    exerciseChart = echarts.init(exerciseChartRef.value)
  }

  const dates = Object.keys(data).sort()
  const values = dates.map((date) => data[date])

  const option: echarts.EChartsOption = {
    tooltip: {
      trigger: 'axis',
      formatter: (params: any) => {
        const param = params[0]
        return `${param.name}<br/>运动时长: ${formatDuration(param.value)}`
      },
    },
    xAxis: {
      type: 'category',
      data: dates.map((date) => date.substring(5)), // 只显示月-日
    },
    yAxis: {
      type: 'value',
      name: '时长（分钟）',
    },
    series: [
      {
        name: '运动时长',
        type: 'bar',
        data: values,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: '#67c23a' },
            { offset: 1, color: '#85ce61' },
          ]),
        },
      },
    ],
    grid: {
      left: '3%',
      right: '4%',
      bottom: '3%',
      containLabel: true,
    },
  }

  exerciseChart.setOption(option)
}

/**
 * 渲染运动类型分布图
 */
function renderTypeChart(data: Record<number, number>) {
  if (!typeChartRef.value) return

  if (!typeChart) {
    typeChart = echarts.init(typeChartRef.value)
  }

  // 转换为饼图数据格式
  const pieData = Object.entries(data).map(([typeId, count]) => {
    const type = exerciseTypeList.value.find((t) => t.id === Number(typeId))
    return {
      name: type?.typeName || `类型${typeId}`,
      value: count,
    }
  })

  if (pieData.length === 0) {
    typeChart.setOption({
      title: {
        text: '暂无数据',
        left: 'center',
        top: 'center',
        textStyle: {
          color: '#909399',
        },
      },
    })
    return
  }

  const option: echarts.EChartsOption = {
    tooltip: {
      trigger: 'item',
      formatter: '{a} <br/>{b}: {c} ({d}%)',
    },
    legend: {
      orient: 'vertical',
      left: 'left',
    },
    series: [
      {
        name: '运动类型',
        type: 'pie',
        radius: ['40%', '70%'],
        avoidLabelOverlap: false,
        itemStyle: {
          borderRadius: 10,
          borderColor: '#fff',
          borderWidth: 2,
        },
        label: {
          show: false,
          position: 'center',
        },
        emphasis: {
          label: {
            show: true,
            fontSize: 20,
            fontWeight: 'bold',
          },
        },
        labelLine: {
          show: false,
        },
        data: pieData,
      },
    ],
  }

  typeChart.setOption(option)
}

/**
 * 查询
 */
function handleSearch() {
  loadReportData()
}

/**
 * 重置
 */
function handleReset() {
  initDateRange()
  loadReportData()
}

/**
 * 快捷日期范围：最近 N 天
 */
function quickRange(days: number) {
  const end = new Date()
  const start = new Date()
  // 最近 N 天：包含今天，因此从今天往前推 (days - 1) 天
  start.setDate(end.getDate() - (days - 1))

  const startStr = formatDate(start)
  const endStr = formatDate(end)

  dateRange.value = [startStr, endStr]
  loadReportData()
}

/**
 * 全部：清空日期范围，让后端按全部数据统计
 */
function showAll() {
  dateRange.value = null
  loadReportData()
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
 * 格式化卡路里
 */
function formatCalories(calories: number): string {
  if (!calories || calories === 0) return '0'
  if (calories >= 1000) {
    return `${(calories / 1000).toFixed(1)}k`
  }
  return String(calories)
}

/**
 * 监听窗口大小变化，重新调整图表大小
 */
function handleResize() {
  sleepChart?.resize()
  exerciseChart?.resize()
  typeChart?.resize()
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

onMounted(() => {
  initDateRange()
  loadReportData()
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  sleepChart?.dispose()
  exerciseChart?.dispose()
  typeChart?.dispose()
})
</script>

<style scoped>
.health-report-page { padding: 4px; }
.health-report-page :deep(.el-card){ border-radius:14px; border:1px solid #e5e7eb; }

.page-header {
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

.report-content {
  min-height: 400px;
}

.summary-cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 16px;
  margin-bottom: 24px;
}

.summary-card {
  height: 100%;
}

.card-content {
  display: flex;
  align-items: center;
  padding: 10px 0;
}

.card-icon {
  width: 60px;
  height: 60px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 28px;
  margin-right: 16px;
}

.sleep-icon {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.exercise-icon {
  background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
  color: white;
}

.card-info {
  flex: 1;
}

.card-label {
  font-size: 14px;
  color: #909399;
  margin-bottom: 8px;
}

.card-value {
  font-size: 24px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 4px;
}

.card-desc {
  font-size: 12px;
  color: #c0c4cc;
}

.charts-section {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
  gap: 16px;
}

.chart-card {
  height: 400px;
}

.chart-header {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.chart-container {
  width: 100%;
  height: 320px;
}
</style>

