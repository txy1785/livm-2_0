<template>
  <div class="home-page">
    <section class="welcome-section">
      <h1 class="welcome-title">今日概览</h1>
      <p class="welcome-subtitle">欢迎回来，这是你的生活管理仪表盘</p>
    </section>

    <section class="stats-grid">
      <el-card
        v-for="stat in stats"
        :key="stat.title"
        shadow="hover"
        class="stat-card"
        @click="stat.action"
      >
        <div class="stat-header">
          <span class="stat-title">{{ stat.title }}</span>
          <div class="stat-icon" :class="stat.bgClass">
            <el-icon :class="stat.iconClass"><component :is="stat.icon" /></el-icon>
          </div>
        </div>
        <div class="stat-value">{{ stat.value }}</div>
        <div class="stat-desc">{{ stat.description }}</div>
      </el-card>
    </section>


    <section class="quick-section">
      <h2 class="quick-title">快捷入口</h2>
      <div class="quick-grid">
        <el-card
          v-for="link in quickLinks"
          :key="link.title"
          shadow="hover"
          class="quick-card"
          @click="link.action"
        >
          <div class="quick-content">
            <div class="quick-icon-wrap">
              <el-icon class="quick-icon"><component :is="link.icon" /></el-icon>
            </div>
            <div>
              <div class="quick-item-title">{{ link.title }}</div>
              <div class="quick-item-desc">{{ link.description }}</div>
            </div>
          </div>
        </el-card>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import {
  Calendar,
  Wallet,
  Notebook,
  List,
  TrendCharts,
  Folder,
  DataLine,
  Document,
} from '@element-plus/icons-vue'

const router = useRouter()
const now = new Date()
const year = now.getFullYear()
const month = now.getMonth() + 1

const formatMoney = (num: number) => `¥${num.toFixed(0)}`

const goTodayTasks = () => router.push('/tasks/today')
const goFinance = () => router.push('/finance/accounts')
const goSchedules = () => router.push('/schedules')
const goKnowledge = () => router.push('/kb')
const goHealthSleep = () => router.push('/health')
const goHabits = () => router.push('/habits')
const goAssets = () => router.push('/assets')
const goDashboard = () => router.push('/dashboard')

const stats = computed(() => [
  {
    title: '待办事项',
    value: 0,
    description: '未完成任务',
    icon: List,
    iconClass: 'text-amber',
    bgClass: 'bg-amber',
    action: goTodayTasks,
  },
  {
    title: '今日日程',
    value: 0,
    description: '待处理事件',
    icon: Calendar,
    iconClass: 'text-blue',
    bgClass: 'bg-blue',
    action: goSchedules,
  },
  {
    title: '本月收入',
    value: formatMoney(0),
    description: `${year}年${month}月总收入`,
    icon: DataLine,
    iconClass: 'text-emerald',
    bgClass: 'bg-emerald',
    action: goFinance,
  },
  {
    title: '本月支出',
    value: formatMoney(0),
    description: `${year}年${month}月总支出`,
    icon: Wallet,
    iconClass: 'text-rose',
    bgClass: 'bg-rose',
    action: goFinance,
  },
  {
    title: '习惯打卡',
    value: 0,
    description: '持续打卡中',
    icon: TrendCharts,
    iconClass: 'text-purple',
    bgClass: 'bg-purple',
    action: goHabits,
  },
  {
    title: '资产文件',
    value: 0,
    description: '已存储资源',
    icon: Folder,
    iconClass: 'text-orange',
    bgClass: 'bg-orange',
    action: goAssets,
  },
])

const quickLinks = [
  { title: '待办事项', description: '管理日常任务', icon: List, action: goTodayTasks },
  { title: '日程日历', description: '安排你的时间', icon: Calendar, action: goSchedules },
  { title: '记账理财', description: '追踪收支状况', icon: Wallet, action: goFinance },
  { title: '习惯打卡', description: '养成好习惯', icon: TrendCharts, action: goHabits },
  { title: '笔记记录', description: '快速记录想法', icon: Document, action: goKnowledge },
  { title: '知识库', description: '整理你的知识', icon: Notebook, action: goDashboard },
]
</script>

<style scoped>
.home-page {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.welcome-title {
  margin: 0;
  font-size: 28px;
  font-weight: 600;
  color: #0f172a;
}

.welcome-subtitle {
  margin: 8px 0 0;
  color: #64748b;
}

.stats-grid {
  display: grid;
  gap: 16px;
  grid-template-columns: repeat(1, minmax(0, 1fr));
}

.stat-card {
  border-radius: 12px;
  cursor: pointer;
}

.stat-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.stat-title {
  font-size: 14px;
  font-weight: 500;
  color: #64748b;
}

.stat-icon {
  border-radius: 10px;
  padding: 8px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

.stat-value {
  margin-top: 8px;
  font-size: 28px;
  font-weight: 700;
  color: #0f172a;
}

.stat-desc {
  margin-top: 2px;
  font-size: 12px;
  color: #94a3b8;
}

.quick-title {
  margin: 0 0 16px;
  font-size: 20px;
  font-weight: 600;
  color: #0f172a;
}

.quick-grid {
  display: grid;
  gap: 16px;
  grid-template-columns: repeat(1, minmax(0, 1fr));
}

.quick-card {
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.2s ease;
}

.quick-card:hover {
  transform: translateY(-1px);
}

.quick-content {
  display: flex;
  align-items: center;
  gap: 14px;
}

.quick-icon-wrap {
  width: 48px;
  height: 48px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(59, 130, 246, 0.1);
}

.quick-icon {
  font-size: 22px;
  color: #2563eb;
}

.quick-item-title {
  font-size: 16px;
  font-weight: 600;
  color: #1e293b;
}

.quick-item-desc {
  margin-top: 4px;
  font-size: 13px;
  color: #64748b;
}

.bg-amber { background: #fffbeb; }
.bg-blue { background: #eff6ff; }
.bg-emerald { background: #ecfdf5; }
.bg-rose { background: #fff1f2; }
.bg-purple { background: #faf5ff; }
.bg-orange { background: #fff7ed; }

.text-amber { color: #d97706; }
.text-blue { color: #2563eb; }
.text-emerald { color: #059669; }
.text-rose { color: #e11d48; }
.text-purple { color: #9333ea; }
.text-orange { color: #ea580c; }

@media (min-width: 640px) {
  .stats-grid,
  .quick-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (min-width: 1024px) {
  .stats-grid,
  .quick-grid {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}
</style>
