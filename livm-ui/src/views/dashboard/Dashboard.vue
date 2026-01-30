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

      <!-- 统计卡片 -->
      <el-row :gutter="20" class="stats-row">
        <el-col :xs="12" :sm="12" :md="6" :lg="6">
          <StatCard
            type="pending"
            :value="summary.pendingTaskCount || 0"
            label="待办任务"
          />
        </el-col>
        <el-col :xs="12" :sm="12" :md="6" :lg="6">
          <StatCard
            type="overdue"
            :value="summary.overdueTaskCount || 0"
            label="逾期任务"
          />
        </el-col>
        <el-col :xs="12" :sm="12" :md="6" :lg="6">
          <StatCard
            type="schedule"
            :value="summary.todayScheduleCount || 0"
            label="今日日程"
          />
        </el-col>
        <el-col :xs="12" :sm="12" :md="6" :lg="6">
          <StatCard
            type="note"
            :value="summary.noteCount || 0"
            label="笔记总数"
          />
        </el-col>
      </el-row>
  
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
  
      <!-- 最近笔记 -->
      <el-card shadow="never" class="recent-notes-card">
        <template #header>
          <span>最近笔记</span>
        </template>
        <div v-loading="loading">
          <el-empty 
            v-if="!loading && summary.recentNotes.length === 0" 
            description="暂无笔记"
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
    </div>
  </template>
  
  <script setup lang="ts">
  import { computed, ref, onMounted } from 'vue'
  import { useRouter } from 'vue-router'
  import { ElMessage } from 'element-plus'
  import StatCard from '@/components/StatCard.vue'
  import ScheduleTimeline from '@/components/ScheduleTimeline.vue'
  import TodayTaskList from '@/components/TodayTaskList.vue'
  import { getDashboardSummary } from '@/api/dashboard'
  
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
  const summary = ref<any>({
    pendingTaskCount: 0,
    overdueTaskCount: 0,
    todayScheduleCount: 0,
    noteCount: 0,
    recentNotes: []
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
    } catch (error: any) {
      ElMessage.error(error.message || '加载仪表盘数据失败')
    } finally {
      loading.value = false
    }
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