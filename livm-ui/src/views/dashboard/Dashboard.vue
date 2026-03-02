<template>
    <div class="dashboard-page">
      <!-- 生活化顶部：问候 + 今日小结 + 快捷入口（同时保留数据感） -->
      <el-card shadow="never" class="dashboard-hero card-fade-up">
        <div class="hero-left">
          <div class="hero-subtitle">{{ greeting }}</div>
          <div class="hero-title">生活看板</div>
          <div class="hero-meta">
            <span class="hero-date">{{ todayText }}</span>
            <span class="hero-dot">·</span>
            <span class="hero-tip">
              待办 {{ summary.pendingTaskCount || 0 }} · 日程 {{ summary.todayScheduleCount || 0 }} · 逾期 {{ summary.overdueTaskCount || 0 }}
            </span>
          </div>
          <div class="hero-actions">
            <el-button type="primary" @click="go('/tasks/today')">安排今天</el-button>
            <el-button type="success" plain @click="go('/schedules')">看看日程</el-button>
            <el-button type="warning" plain @click="go('/finance/records')">记一笔收支</el-button>
            <el-button link @click="go('/home')">
              <el-icon><House /></el-icon>
              返回首页
            </el-button>
          </div>
        </div>
        <div class="hero-right">
          <div class="hero-pill">
            <div class="pill-day">{{ dayOfMonth }}</div>
            <div class="pill-week">星期{{ weekdayText }}</div>
            <div class="pill-month">{{ month }}月</div>
          </div>
        </div>
      </el-card>

      <!-- 核心统计卡片（突出显示） -->
      <el-row :gutter="20" class="stats-row">
        <el-col :xs="12" :sm="12" :md="8" :lg="8">
          <StatCard
            type="pending"
            :value="summary.pendingTaskCount || 0"
            label="待办任务"
            class="stat-card-primary"
          />
        </el-col>
        <el-col :xs="12" :sm="12" :md="8" :lg="8">
          <StatCard
            type="overdue"
            :value="summary.overdueTaskCount || 0"
            label="逾期任务"
            class="stat-card-primary"
          />
        </el-col>
        <el-col :xs="12" :sm="12" :md="8" :lg="8">
          <StatCard
            type="schedule"
            :value="summary.todayScheduleCount || 0"
            label="今日日程"
            class="stat-card-primary"
          />
        </el-col>
      </el-row>

      <!-- 次要统计（可折叠） -->
      <el-collapse v-model="collapseActiveNames" class="secondary-stats-collapse">
        <el-collapse-item name="more" :title="`更多统计（笔记总数：${summary.noteCount || 0}）`">
          <el-row :gutter="20">
            <el-col :xs="12" :sm="12" :md="6" :lg="6">
              <StatCard
                type="note"
                :value="summary.noteCount || 0"
                label="笔记总数"
              />
            </el-col>
          </el-row>
        </el-collapse-item>
      </el-collapse>

      <!-- 预算使用情况卡片（可折叠，有预警时自动展开） -->
      <el-collapse v-model="budgetCollapseActiveNames" class="budget-collapse">
        <el-collapse-item
          v-if="budgetStatus.length > 0"
          name="budget"
          :title="budgetWarnings.length > 0 ? `预算预警（${budgetWarnings.length}个）` : '预算使用情况'"
          :class="{ 'has-warning': budgetWarnings.length > 0 }"
        >
          <el-card shadow="never" :class="['budget-status-card', { 'has-warning': budgetWarnings.length > 0 }]">
        <template #header>
          <div class="budget-status-header">
            <el-icon class="status-icon"><Tickets /></el-icon>
            <span>{{ budgetWarnings.length > 0 ? '预算预警' : '预算使用情况' }}</span>
            <el-tag v-if="budgetWarnings.length > 0" type="warning" size="small" style="margin-left: 8px">
              {{ budgetWarnings.length }}个预警
            </el-tag>
          </div>
        </template>
        <div class="budget-status-list">
          <div
            v-for="status in budgetStatus"
            :key="status.id"
            class="budget-status-item"
            :class="{ 'is-warning': status.percentage >= 80 }"
          >
            <div class="status-info">
              <div class="status-title">
                {{ status.categoryName || '总预算' }}
                <el-tag
                  v-if="status.percentage >= 80"
                  :type="status.percentage >= 100 ? 'danger' : 'warning'"
                  size="small"
                  style="margin-left: 8px"
                >
                  {{ status.percentage >= 100 ? '超预算' : '接近预算' }}
                </el-tag>
              </div>
              <div class="status-desc">
                {{ status.budgetType === 1 ? '月度预算' : '年度预算' }}
                {{ status.budgetYear }}{{ status.budgetMonth ? `年${status.budgetMonth}月` : '年' }}
              </div>
            </div>
            <div class="status-progress">
              <el-progress
                :percentage="status.percentage"
                :color="getProgressColor(status.percentage)"
                :stroke-width="8"
              />
              <div class="progress-text">
                已用：{{ formatAmount(status.actualAmount) }} / 预算：{{ formatAmount(status.budgetAmount) }}
                ({{ status.percentage.toFixed(1) }}%)
              </div>
            </div>
          </div>
        </div>
      </el-card>
        </el-collapse-item>
      </el-collapse>

      <!-- 主要内容区域 -->
      <el-row :gutter="20" class="content-row">
        <!-- 左侧：今日日程时间轴 -->
        <el-col :xs="24" :sm="24" :md="12" :lg="12">
          <ScheduleTimeline />
        </el-col>
  
        <!-- 右侧：今日任务清单 -->
        <el-col :xs="24" :sm="24" :md="12" :lg="12">
          <TodayTaskList />
        </el-col>
      </el-row>
  
      <!-- 最近笔记（可折叠） -->
      <el-collapse v-model="notesCollapseActiveNames" class="notes-collapse">
        <el-collapse-item name="notes" title="最近笔记">
          <el-card shadow="never" class="recent-notes-card">
            <template #header>
              <span>最近笔记</span>
            </template>
        <div v-loading="loading">
          <EmptyState 
            v-if="!loading && summary.recentNotes.length === 0"
            type="note"
            @action="go('/kb')"
          />
          <div v-else class="notes-list">
            <div
              v-for="note in summary.recentNotes"
              :key="note.id"
              class="note-item"
              @click="handleNoteClick(note)"
            >
              <div class="note-title">{{ note.title }}</div>
              <div class="note-meta">
                <el-tag size="small" type="info">{{ note.folderName }}</el-tag>
                <span class="note-time">{{ formatDateTime(note.updateTime) }}</span>
              </div>
            </div>
          </div>
        </div>
          </el-card>
        </el-collapse-item>
      </el-collapse>
    </div>
  </template>
  
  <script setup lang="ts">
  import { computed, ref, onMounted } from 'vue'
  import { useRouter } from 'vue-router'
  import { ElMessage } from 'element-plus'
  import { Warning, Tickets, House } from '@element-plus/icons-vue'
  import StatCard from '@/components/StatCard.vue'
  import ScheduleTimeline from '@/components/ScheduleTimeline.vue'
  import TodayTaskList from '@/components/TodayTaskList.vue'
  import EmptyState from '@/components/EmptyState.vue'
  import { getDashboardSummary } from '@/api/dashboard'
  import { listBudgets } from '@/api/finance/budget'
  import { sumAmountByCategory } from '@/api/finance/record'
  
  const router = useRouter()
  
  const now = new Date()
  const month = now.getMonth() + 1
  const dayOfMonth = now.getDate()
  const weekdayText = computed(() => {
    const map = ['日', '一', '二', '三', '四', '五', '六']
    return map[now.getDay()]
  })

  const todayText = computed(() => {
    const year = now.getFullYear()
    const m = month
    const d = dayOfMonth
    return `${year} 年 ${m} 月 ${d} 日`
  })

  const greeting = computed(() => {
    const hour = new Date().getHours()
    if (hour < 11) return '早上好，愿你今天轻松又高效'
    if (hour < 14) return '中午好，别忘了好好吃饭'
    if (hour < 18) return '下午好，慢一点也没关系'
    return '晚上好，今天也辛苦啦'
  })

  const loading = ref(false)
  const collapseActiveNames = ref<string[]>([]) // 默认折叠次要统计
  const budgetCollapseActiveNames = ref<string[]>([]) // 预算折叠状态
  const notesCollapseActiveNames = ref<string[]>([]) // 笔记折叠状态
  const summary = ref<any>({
    pendingTaskCount: 0,
    overdueTaskCount: 0,
    todayScheduleCount: 0,
    noteCount: 0,
    recentNotes: []
  })
  const budgetStatus = ref<any[]>([])
  const budgetWarnings = computed(() => {
    return budgetStatus.value.filter((status) => status.percentage >= 80)
  })
  
  // 加载仪表盘数据
  async function loadDashboard() {
    loading.value = true
    try {
      const res = await getDashboardSummary()
      summary.value = res || {
        pendingTaskCount: 0,
        overdueTaskCount: 0,
        todayScheduleCount: 0,
        noteCount: 0,
        recentNotes: []
      }
      await loadBudgetStatus()
    } catch (error: any) {
      ElMessage.error(error.message || '加载仪表盘数据失败')
    } finally {
      loading.value = false
    }
  }

  // 加载预算使用情况
  async function loadBudgetStatus() {
    try {
      const now = new Date()
      const year = now.getFullYear()
      const month = now.getMonth() + 1
      
      // 获取当前月份的预算
      const budgets = await listBudgets(year, month)
      if (!budgets || budgets.length === 0) {
        budgetStatus.value = []
        return
      }
      
      // 计算日期范围
      const startDate = `${year}-${String(month).padStart(2, '0')}-01`
      const endDate = new Date(year, month, 0).toISOString().split('T')[0]
      
      // 获取支出统计
      const expenseByCategory = await sumAmountByCategory(2, startDate, endDate)
      
      // 计算所有预算的使用情况
      const statusList: any[] = []
      for (const budget of budgets) {
        const actualAmount = budget.categoryId
          ? (expenseByCategory[budget.categoryId] || 0)
          : Object.values(expenseByCategory).reduce((sum: number, val: number) => sum + val, 0)
        
        const percentage = budget.budgetAmount > 0
          ? (actualAmount / budget.budgetAmount) * 100
          : 0
        
        statusList.push({
          ...budget,
          actualAmount,
          percentage: Math.min(percentage, 100),
          categoryName: budget.categoryName || '总预算',
        })
      }
      
      budgetStatus.value = statusList
      // 如果有预警，自动展开预算卡片
      if (statusList.some((s) => s.percentage >= 80)) {
        budgetCollapseActiveNames.value = ['budget']
      }
    } catch (error: any) {
      console.error('加载预算使用情况失败', error)
      budgetStatus.value = []
    }
  }

  function getProgressColor(percentage: number): string {
    if (percentage < 80) return '#67c23a'  // 绿色
    if (percentage < 100) return '#e6a23c'  // 黄色
    return '#f56c6c'  // 红色
  }

  function formatAmount(amount: number): string {
    if (amount == null) return '0.00'
    return amount.toLocaleString('zh-CN', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2,
    })
  }

  function go(path: string) {
    router.push(path)
  }
  
  // 笔记点击
  function handleNoteClick(note: any) {
    // TODO: 跳转到笔记详情页
    // ElMessage.info(`点击了笔记：${note.title}`)
    router.push({path: '/kb', query: { noteId: note.id}})
  }
  
  // 格式化日期时间
  function formatDateTime(dateTime: string): string {
    const date = new Date(dateTime)
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    const hours = String(date.getHours()).padStart(2, '0')
    const minutes = String(date.getMinutes()).padStart(2, '0')
    return `${year}-${month}-${day} ${hours}:${minutes}`
  }
  
  onMounted(() => {
    loadDashboard()
  })
  </script>
  
  <style scoped>
  .dashboard-page {
    padding: 16px 20px;
  }

  .dashboard-hero {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 14px 18px;
    border-radius: 16px;
    background: radial-gradient(circle at 0% 0%, #ffe7ba, #ffd1a1, #fff7e6);
    border: none;
    margin-bottom: 12px;
  }

  .hero-left {
    flex: 1;
    min-width: 0;
  }

  .hero-subtitle {
    font-size: 13px;
    color: #a65d12;
    margin-bottom: 6px;
  }

  .hero-title {
    font-size: 20px;
    font-weight: 800;
    color: #7c3a00;
    letter-spacing: 0.2px;
  }

  .hero-meta {
    margin-top: 6px;
    font-size: 13px;
    color: #b26b1a;
    display: flex;
    align-items: center;
    gap: 6px;
    flex-wrap: wrap;
  }

  .hero-dot {
    opacity: 0.7;
  }

  .hero-actions {
    margin-top: 12px;
    display: flex;
    gap: 10px;
    flex-wrap: wrap;
  }

  .hero-right {
    display: flex;
    justify-content: flex-end;
    align-items: center;
    padding-left: 16px;
  }

  .hero-pill {
    width: 110px;
    height: 110px;
    border-radius: 24px;
    background: rgba(255, 255, 255, 0.85);
    box-shadow: 0 10px 24px rgba(0, 0, 0, 0.06);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 2px;
  }

  .pill-day {
    font-size: 34px;
    font-weight: 800;
    color: #cf5f00;
    line-height: 1;
  }

  .pill-week {
    font-size: 13px;
    color: #a65d12;
  }

  .pill-month {
    font-size: 12px;
    color: #a6a6a6;
  }
  
  .stats-row {
    margin-bottom: 16px;
  }

  .stat-card-primary {
    transform: scale(1);
    transition: transform 0.2s ease;
  }

  .stat-card-primary:hover {
    transform: scale(1.02);
  }

  .secondary-stats-collapse,
  .budget-collapse,
  .notes-collapse {
    margin-bottom: 16px;
    border: none;
    background: transparent;
  }

  .secondary-stats-collapse :deep(.el-collapse-item__header),
  .budget-collapse :deep(.el-collapse-item__header),
  .notes-collapse :deep(.el-collapse-item__header) {
    background: #f5f7fa;
    border-radius: 8px;
    padding: 12px 16px;
    font-weight: 500;
    color: #606266;
  }

  .budget-collapse .has-warning :deep(.el-collapse-item__header) {
    background: #fef0e6;
    color: #e6a23c;
  }

  .secondary-stats-collapse :deep(.el-collapse-item__content),
  .budget-collapse :deep(.el-collapse-item__content),
  .notes-collapse :deep(.el-collapse-item__content) {
    padding: 16px 0;
  }
  
  .content-row {
    margin-bottom: 16px;
  }
  
  .recent-notes-card {
    margin-top: 12px;
  }
  
  .notes-list {
    display: flex;
    flex-direction: column;
    gap: 12px;
  }
  
  .note-item {
    padding: 12px;
    border: 1px solid #ebeef5;
    border-radius: 4px;
    cursor: pointer;
    transition: all 0.3s;
  }
  
  .note-item:hover {
    border-color: #409eff;
    background-color: #ecf5ff;
  }
  
  .note-title {
    font-size: 16px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 8px;
  }
  
  .note-meta {
    display: flex;
    align-items: center;
    gap: 12px;
  }
  
  .note-time {
    color: #909399;
    font-size: 13px;
  }

  .budget-status-card {
    margin-top: 12px;
    border-left: 4px solid #409eff;
    transition: all 0.3s;
  }

  .budget-status-card.has-warning {
    border-left-color: #e6a23c;
    box-shadow: 0 2px 12px rgba(230, 162, 60, 0.2);
  }

  .budget-status-header {
    display: flex;
    align-items: center;
    gap: 8px;
    font-weight: 600;
    color: #409eff;
  }

  .budget-status-card.has-warning .budget-status-header {
    color: #e6a23c;
  }

  .status-icon {
    font-size: 18px;
  }

  .budget-status-list {
    display: flex;
    flex-direction: column;
    gap: 16px;
  }

  .budget-status-item {
    padding: 12px;
    background: #f0f9ff;
    border-radius: 8px;
    border: 1px solid #d1ecf1;
    transition: all 0.3s;
  }

  .budget-status-item.is-warning {
    background: #fef0e6;
    border-color: #fde2cd;
  }

  .status-info {
    margin-bottom: 12px;
  }

  .status-title {
    font-size: 16px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 4px;
    display: flex;
    align-items: center;
  }

  .status-desc {
    font-size: 13px;
    color: #909399;
  }

  .status-progress {
    margin-top: 8px;
  }

  .progress-text {
    font-size: 12px;
    color: #606266;
    margin-top: 4px;
  }

  @media (max-width: 768px) {
    .dashboard-hero {
      flex-direction: column;
      align-items: flex-start;
      gap: 12px;
    }

    .hero-right {
      padding-left: 0;
    }
  }
  </style>