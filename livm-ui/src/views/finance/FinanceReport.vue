<template>
  <div class="finance-report-page">
    <div class="page-header">
      <div>
        <h2>报表分析</h2>
        <p>回顾收支趋势与结构</p>
      </div>
      <el-button class="back-btn" @click="goTo('/finance/records')">返回记账理财</el-button>
    </div>

    <!-- 汇总统计卡片 -->
    <el-row :gutter="20" class="stats-row">
      <el-col :xs="12" :sm="12" :md="6" :lg="6">
        <el-card shadow="hover" class="stat-card income-card">
          <div class="stat-content">
            <div class="stat-label">收入总额</div>
            <div class="stat-value income-value">
              {{ formatAmount(summary.incomeTotal) }}
            </div>
          </div>
        </el-card>
      </el-col>
      
      <el-col :xs="12" :sm="12" :md="6" :lg="6">
        <el-card shadow="hover" class="stat-card expense-card">
          <div class="stat-content">
            <div class="stat-label">支出总额</div>
            <div class="stat-value expense-value">
              {{ formatAmount(summary.expenseTotal) }}
            </div>
          </div>
        </el-card>
      </el-col>
      
      <el-col :xs="12" :sm="12" :md="6" :lg="6">
        <el-card shadow="hover" class="stat-card balance-card">
          <div class="stat-content">
            <div class="stat-label">结余</div>
            <div class="stat-value" :class="summary.balance >= 0 ? 'income-value' : 'expense-value'">
              {{ formatAmount(summary.balance) }}
            </div>
          </div>
        </el-card>
      </el-col>
      
      <el-col :xs="12" :sm="12" :md="6" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-label">统计周期</div>
            <div class="stat-value period-value">
              {{ summary.startDate }} 至 {{ summary.endDate }}
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 日期筛选 -->
    <el-card shadow="never" class="filter-card">
      <el-form :inline="true" :model="dateQuery">
        <el-form-item label="开始日期">
          <el-date-picker
            v-model="dateQuery.startDate"
            type="date"
            placeholder="选择开始日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            style="width: 180px"
          />
        </el-form-item>
        
        <el-form-item label="结束日期">
          <el-date-picker
            v-model="dateQuery.endDate"
            type="date"
            placeholder="选择结束日期"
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
    </el-card>

    <!-- 图表区域 -->
    <el-row :gutter="20" class="charts-row">
      <!-- 收支趋势图 -->
      <el-col :xs="24" :sm="24" :md="12" :lg="12">
        <el-card shadow="never">
          <template #header>
            <span>月度收支趋势</span>
          </template>
          <div
            ref="trendChartRef"
            style="width: 100%; height: 400px;"
            v-loading="chartLoading"
          ></div>
        </el-card>
      </el-col>
      
      <!-- 支出分类统计（饼图） -->
      <el-col :xs="24" :sm="24" :md="12" :lg="12">
        <el-card shadow="never">
          <template #header>
            <span>支出分类统计</span>
          </template>
          <div
            ref="expensePieChartRef"
            style="width: 100%; height: 400px;"
            v-loading="chartLoading"
          ></div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 收入分类统计 -->
    <el-card shadow="never" class="chart-card">
      <template #header>
        <span>收入分类统计</span>
      </template>
      <div
        ref="incomePieChartRef"
        style="width: 100%; height: 400px;"
        v-loading="chartLoading"
      ></div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, nextTick, onBeforeUnmount } from 'vue'
import { ElMessage } from 'element-plus'
import { useRouter } from 'vue-router'
import * as echarts from 'echarts'
import type { FinanceSummary } from '@/api/finance/report'
import type { FinanceCategory } from '@/api/finance/category'
import { getSummary, getMonthlyTrend } from '@/api/finance/report'
import { listCategories } from '@/api/finance/category'

// ========== 响应式数据 ==========

const loading = ref(false)
const chartLoading = ref(false)
const router = useRouter()

const summary = ref<FinanceSummary>({
  incomeTotal: 0,
  expenseTotal: 0,
  balance: 0,
  incomeByCategory: {},
  expenseByCategory: {},
  startDate: '',
  endDate: '',
})

const categoryList = ref<FinanceCategory[]>([])

const dateQuery = reactive({
  startDate: undefined as string | undefined,
  endDate: undefined as string | undefined,
})

// 图表实例
const trendChartRef = ref<HTMLDivElement>()
const expensePieChartRef = ref<HTMLDivElement>()
const incomePieChartRef = ref<HTMLDivElement>()

let trendChart: echarts.ECharts | null = null
let expensePieChart: echarts.ECharts | null = null
let incomePieChart: echarts.ECharts | null = null

// ========== 方法 ==========

/**
 * 加载汇总数据
 */
async function loadSummary() {
  chartLoading.value = true
  try {
    const res = await getSummary(dateQuery.startDate, dateQuery.endDate)
    summary.value = res || {
      incomeTotal: 0,
      expenseTotal: 0,
      balance: 0,
      incomeByCategory: {},
      expenseByCategory: {},
      startDate: '',
      endDate: '',
    }
    
    // 加载图表数据
    await loadCharts()
  } catch (error: any) {
    ElMessage.error(error.message || '加载汇总数据失败')
  } finally {
    chartLoading.value = false
  }
}

/**
 * 加载分类列表
 */
async function loadCategories() {
  try {
    const res = await listCategories()
    categoryList.value = Array.isArray(res) ? res : []
  } catch (error: any) {
    ElMessage.error(error.message || '加载分类列表失败')
  }
}

/**
 * 加载图表数据
 */
async function loadCharts() {
  await nextTick()  // 等待 DOM 更新
  
  // 加载趋势图
  loadTrendChart()
  
  // 加载饼图
  loadExpensePieChart()
  loadIncomePieChart()
}

/**
 * 加载收支趋势图
 * 
 * 为什么使用折线图？
 * - 趋势图适合展示时间序列数据
 * - 可以同时展示收入和支出两条线
 * - 便于对比分析
 */
async function loadTrendChart() {
  if (!trendChartRef.value) return
  
  try {
    const now = new Date()
    const year = now.getFullYear()
    
    // 获取收入和支出趋势
    const [incomeTrend, expenseTrend] = await Promise.all([
      getMonthlyTrend(1, year),
      getMonthlyTrend(2, year),
    ])
    
    // 初始化图表
    if (!trendChart) {
      trendChart = echarts.init(trendChartRef.value)
    }
    
    // 配置选项
    const option = {
      title: {
        text: `${year}年收支趋势`,
        left: 'center',
      },
      tooltip: {
        trigger: 'axis',
        formatter: (params: any) => {
          let result = `${params[0].axisValue}月<br/>`
          params.forEach((item: any) => {
            result += `${item.seriesName}: ${formatAmount(item.value)}<br/>`
          })
          return result
        },
      },
      legend: {
        data: ['收入', '支出'],
        bottom: 10,
      },
      xAxis: {
        type: 'category',
        data: ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月'],
      },
      yAxis: {
        type: 'value',
        axisLabel: {
          formatter: (value: number) => formatAmount(value),
        },
      },
      series: [
        {
          name: '收入',
          type: 'line',
          data: Object.values(incomeTrend),
          itemStyle: { color: '#67c23a' },
          smooth: true,
        },
        {
          name: '支出',
          type: 'line',
          data: Object.values(expenseTrend),
          itemStyle: { color: '#f56c6c' },
          smooth: true,
        },
      ],
    }
    
    trendChart.setOption(option)
    
    // 响应式调整
    window.addEventListener('resize', () => {
      trendChart?.resize()
    })
  } catch (error: any) {
    console.error('加载趋势图失败', error)
  }
}

/**
 * 加载支出分类饼图
 * 
 * 为什么使用饼图？
 * - 饼图适合展示分类占比
 * - 直观显示各分类的支出比例
 * - 易于理解
 */
function loadExpensePieChart() {
  if (!expensePieChartRef.value) return
  
  try {
    // 初始化图表
    if (!expensePieChart) {
      expensePieChart = echarts.init(expensePieChartRef.value)
    }
    
    // 准备数据
    const data = Object.entries(summary.value.expenseByCategory).map(([categoryId, amount]) => {
      const category = categoryList.value.find((c) => c.id === parseInt(categoryId))
      return {
        name: category?.categoryName || '未知分类',
        value: amount,
      }
    })
    
    if (data.length === 0) {
      expensePieChart.setOption({
        title: {
          text: '暂无数据',
          left: 'center',
          top: 'center',
        },
      })
      return
    }
    
    // 配置选项
    const option = {
      tooltip: {
        trigger: 'item',
        formatter: (params: any) => {
          return `${params.name}<br/>${formatAmount(params.value)} (${params.percent}%)`
        },
      },
      legend: {
        orient: 'vertical',
        left: 'left',
      },
      series: [
        {
          type: 'pie',
          radius: '60%',
          data: data,
          emphasis: {
            itemStyle: {
              shadowBlur: 10,
              shadowOffsetX: 0,
              shadowColor: 'rgba(0, 0, 0, 0.5)',
            },
          },
        },
      ],
    }
    
    expensePieChart.setOption(option)
    
    // 响应式调整
    window.addEventListener('resize', () => {
      expensePieChart?.resize()
    })
  } catch (error: any) {
    console.error('加载支出饼图失败', error)
  }
}

/**
 * 加载收入分类饼图
 */
function loadIncomePieChart() {
  if (!incomePieChartRef) return
  
  try {
    if (!incomePieChart) {
      incomePieChart = echarts.init(incomePieChartRef.value)
    }
    
    const data = Object.entries(summary.value.incomeByCategory).map(([categoryId, amount]) => {
      const category = categoryList.value.find((c) => c.id === parseInt(categoryId))
      return {
        name: category?.categoryName || '未知分类',
        value: amount,
      }
    })
    
    if (data.length === 0) {
      incomePieChart.setOption({
        title: {
          text: '暂无数据',
          left: 'center',
          top: 'center',
        },
      })
      return
    }
    
    const option = {
      tooltip: {
        trigger: 'item',
        formatter: (params: any) => {
          return `${params.name}<br/>${formatAmount(params.value)} (${params.percent}%)`
        },
      },
      legend: {
        orient: 'vertical',
        left: 'left',
      },
      series: [
        {
          type: 'pie',
          radius: '60%',
          data: data,
          emphasis: {
            itemStyle: {
              shadowBlur: 10,
              shadowOffsetX: 0,
              shadowColor: 'rgba(0, 0, 0, 0.5)',
            },
          },
        },
      ],
    }
    
    incomePieChart.setOption(option)
    
    window.addEventListener('resize', () => {
      incomePieChart?.resize()
    })
  } catch (error: any) {
    console.error('加载收入饼图失败', error)
  }
}

/**
 * 查询
 */
function handleSearch() {
  loadSummary()
}

function goTo(path: string) {
  router.push(path)
}

/**
 * 重置
 */
function handleReset() {
  dateQuery.startDate = undefined
  dateQuery.endDate = undefined
  loadSummary()
}

/**
 * 格式化金额
 */
function formatAmount(amount: number): string {
  if (amount == null) return '0.00'
  return amount.toLocaleString('zh-CN', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  })
}

/**
 * 清理图表实例
 * 
 * 为什么需要清理？
 * - 防止内存泄漏
 * - 组件销毁时释放资源
 */
onBeforeUnmount(() => {
  trendChart?.dispose()
  expensePieChart?.dispose()
  incomePieChart?.dispose()
})

// ========== 生命周期 ==========

onMounted(async () => {
  await loadCategories()
  loadSummary()
})
</script>

<style scoped>
undefined
.finance-report-page {
  padding: 12px;
}

.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 18px;
  gap: 16px;
  flex-wrap: wrap;
}

.page-header h2 {
  margin: 0;
  font-size: 22px;
  font-weight: 600;
  color: #0f172a;
}

.page-header p {
  margin: 6px 0 0;
  font-size: 14px;
  color: #94a3b8;
}

.back-btn {
  border-radius: 12px;
  border: 1px solid #e2e8f0;
  color: #475569;
  font-weight: 600;
}

.back-btn:hover {
  border-color: #93c5fd;
  color: #2563eb;
  background: #eff6ff;
}

.stats-row {
  margin-bottom: 20px;
}

.stat-card {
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
}

.income-value {
  color: #67c23a;
}

.expense-value {
  color: #f56c6c;
}

.period-value {
  color: #409eff;
  font-size: 14px;
}

.filter-card {
  margin-bottom: 20px;
}

.charts-row {
  margin-bottom: 20px;
}

.chart-card {
  margin-top: 20px;
}
</style>