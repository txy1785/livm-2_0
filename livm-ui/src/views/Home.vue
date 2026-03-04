<template>
  <div class="home-page">
    <!-- 顶部：生活感欢迎区 + 今日信息（暖色渐变背景，偏日历感） -->
    <el-card shadow="never" class="home-hero card-fade-up">
      <div class="hero-left">
        <div class="hero-subtitle">你好，欢迎回到 Life Manager</div>
        <h1 class="hero-title">今天，先把最重要的几件小事安排好吧</h1>
        <div class="hero-meta">
          <span class="hero-date">{{ todayText }}</span>
          <span class="hero-dot">·</span>
          <span class="hero-tip">适合整理任务、规划收支、记一篇小笔记</span>
        </div>
        <div class="hero-actions">
          <el-button type="primary" @click="goTodayTasks">
            <el-icon><Calendar /></el-icon>
            今日安排
          </el-button>
          <el-button type="success" @click="goFinance" plain>
            <el-icon><Wallet /></el-icon>
            看一眼钱包
          </el-button>
          <el-button link @click="goDashboard">
            <el-icon><DataLine /></el-icon>
            查看仪表盘
          </el-button>
        </div>
      </div>
      <div class="hero-right">
        <!-- 简化版“月视图”，营造日历氛围 -->
        <div class="mini-calendar">
          <div class="calendar-header">
            <span class="calendar-month">{{ monthText }}</span>
            <span class="calendar-year">{{ year }}</span>
          </div>
          <div class="calendar-weekdays">
            <span v-for="d in weekdays" :key="d">{{ d }}</span>
          </div>
          <div class="calendar-days">
            <span
              v-for="day in daysInMonth"
              :key="day"
              class="calendar-day"
              :class="{ 'is-today': day === dayOfMonth }"
            >
              {{ day }}
            </span>
          </div>
        </div>
      </div>
    </el-card>

    <!-- 今日概览（任务 + 日程 + 逾期） -->
    <TodayOverview />

    <!-- 模块入口：任务 / 日程 / 财务 / 知识库 / 健康追踪 -->
    <el-row :gutter="20" class="home-sections">
      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="module-card card-hover-zoom" @click="goTodayTasks">
          <div class="module-icon module-icon-task">
            <el-icon><List /></el-icon>
          </div>
          <div class="module-title">任务 & 清单</div>
          <div class="module-desc">记录待办、规划优先级，让今天的事情有序推进。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="module-card card-hover-zoom" @click="goSchedules">
          <div class="module-icon module-icon-schedule">
            <el-icon><Calendar /></el-icon>
          </div>
          <div class="module-title">日程 & 时间</div>
          <div class="module-desc">用时间轴安排会议、事件和生活中的重要时刻。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="module-card card-hover-zoom" @click="goFinance">
          <div class="module-icon module-icon-finance">
            <el-icon><Wallet /></el-icon>
          </div>
          <div class="module-title">财务管家</div>
          <div class="module-desc">管理账户、记录收支，看看这个月的钱都花到哪儿了。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="module-card card-hover-zoom" @click="goKnowledge">
          <div class="module-icon module-icon-kb">
            <el-icon><Notebook /></el-icon>
          </div>
          <div class="module-title">知识库 & 笔记</div>
          <div class="module-desc">把零散的想法和笔记收好，慢慢积累自己的知识库。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="module-card card-hover-zoom" @click="goHealthSleep">
          <div class="module-icon module-icon-health">
            <el-icon><TrendCharts /></el-icon>
          </div>
          <div class="module-title">健康追踪</div>
          <div class="module-desc">记录作息和运动，让身体状态也成为你生活的一个维度。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="module-card card-hover-zoom" @click="goAssets">
          <div class="module-icon module-icon-asset">
            <el-icon><Folder /></el-icon>
          </div>
          <div class="module-title">个人资产库</div>
          <div class="module-desc">统一管理你的文件资源，图片、文档、视频都在这里。</div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { Calendar, Wallet, Notebook, List, TrendCharts, Folder, DataLine } from '@element-plus/icons-vue'
import TodayOverview from '@/components/TodayOverview.vue'

const router = useRouter()

const now = new Date()
const year = now.getFullYear()
const month = now.getMonth() + 1
const dayOfMonth = now.getDate()

const weekdays = ['一', '二', '三', '四', '五', '六', '日']

const monthText = computed(() => `${month}月`)

const todayText = computed(() => {
  const weekMap = ['日', '一', '二', '三', '四', '五', '六']
  const weekday = weekMap[now.getDay()]
  return `${year} 年 ${month} 月 ${dayOfMonth} 日 · 星期${weekday}`
})

// 简单生成 1~当月天数，用于渲染“日历感”
const daysInMonth = computed(() => {
  const lastDay = new Date(year, month, 0).getDate()
  return Array.from({ length: lastDay }, (_, i) => i + 1)
})

const goTodayTasks = () => {
  router.push('/tasks/today')
}

const goFinance = () => {
  router.push('/finance/accounts')
}

const goSchedules = () => {
  router.push('/schedules')
}

const goKnowledge = () => {
  router.push('/kb')
}

// 健康追踪入口：统一落到健康追踪中心
const goHealthSleep = () => {
  router.push('/health')
}

// 个人资产库入口
const goAssets = () => {
  router.push('/assets')
}

// 仪表盘入口
const goDashboard = () => {
  router.push('/dashboard')
}
</script>

<style scoped>
.home-page {
  padding: 20px 24px;
}

.home-hero {
  display: flex;
  justify-content: space-between;
  align-items: stretch;
  padding: 24px 28px;
  border-radius: 16px;
  background: radial-gradient(circle at 0% 0%, #ffe7ba, #ffd1a1, #fff7e6);
  border: none;
}

.hero-left {
  flex: 1.2;
  padding-right: 24px;
  display: flex;
  flex-direction: column;
  justify-content: center;
}

.hero-subtitle {
  font-size: 14px;
  color: #a65d12;
  margin-bottom: 4px;
}

.hero-title {
  margin: 0;
  font-size: 24px;
  font-weight: 700;
  color: #7c3a00;
}

.hero-meta {
  margin-top: 8px;
  font-size: 13px;
  color: #b26b1a;
  display: flex;
  align-items: center;
  gap: 4px;
}

.hero-dot {
  opacity: 0.7;
}

.hero-actions {
  margin-top: 16px;
  display: flex;
  gap: 12px;
}

.hero-right {
  flex: 0.9;
  display: flex;
  justify-content: flex-end;
  align-items: center;
}

.mini-calendar {
  background: rgba(255, 255, 255, 0.9);
  border-radius: 12px;
  padding: 16px 18px;
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.06);
  min-width: 220px;
}

.calendar-header {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  margin-bottom: 8px;
}

.calendar-month {
  font-size: 18px;
  font-weight: 700;
  color: #cf5f00;
}

.calendar-year {
  font-size: 12px;
  color: #a6a6a6;
}

.calendar-weekdays {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  font-size: 11px;
  color: #b0b0b0;
  margin-bottom: 4px;
}

.calendar-weekdays span {
  text-align: center;
}

.calendar-days {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 2px;
  font-size: 11px;
}

.calendar-day {
  text-align: center;
  padding: 4px 0;
  border-radius: 6px;
  color: #8c8c8c;
}

.calendar-day.is-today {
  background: linear-gradient(135deg, #ff9f43, #ff6f61);
  color: #fff;
  font-weight: 600;
}

.home-sections {
  margin-top: 24px;
}

.module-card {
  border-radius: 14px;
  cursor: pointer;
  border: none;
  padding: 16px 18px;
}

.module-icon {
  width: 36px;
  height: 36px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  margin-bottom: 10px;
}

.module-icon-task {
  background: linear-gradient(135deg, #409eff, #79bbff);
}

.module-icon-schedule {
  background: linear-gradient(135deg, #67c23a, #95d475);
}

.module-icon-finance {
  background: linear-gradient(135deg, #f56c6c, #f89898);
}

.module-icon-kb {
  background: linear-gradient(135deg, #e6a23c, #f3d19e);
}

.module-icon-health {
  background: linear-gradient(135deg, #67c23a, #409eff);
}

.module-icon-asset {
  background: linear-gradient(135deg, #9c27b0, #ba68c8);
}

.module-title {
  font-size: 16px;
  font-weight: 600;
  margin-bottom: 4px;
  color: #303133;
}

.module-desc {
  font-size: 13px;
  color: #909399;
  line-height: 1.5;
}

@media (max-width: 768px) {
  .home-hero {
    flex-direction: column;
    padding: 18px 16px;
  }

  .hero-left {
    padding-right: 0;
    margin-bottom: 16px;
  }

  .hero-title {
    font-size: 20px;
  }

  .hero-actions {
    flex-wrap: wrap;
  }

  .hero-right {
    justify-content: flex-start;
  }
}
</style>