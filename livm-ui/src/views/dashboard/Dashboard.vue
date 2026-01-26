<template>
    <div class="dashboard-page">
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
  import { ref, onMounted } from 'vue'
  import { useRouter } from 'vue-router'
  import { ElMessage } from 'element-plus'
  import StatCard from '@/components/StatCard.vue'
  import ScheduleTimeline from '@/components/ScheduleTimeline.vue'
  import TodayTaskList from '@/components/TodayTaskList.vue'
  import { getDashboardSummary } from '@/api/dashboard'
  
  const router = useRouter()
  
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
    padding: 20px;
    background: #f5f7fa;
    min-height: calc(100vh - 60px);
  }
  
  .stats-row {
    margin-bottom: 20px;
  }
  
  .content-row {
    margin-bottom: 20px;
  }
  
  .recent-notes-card {
    margin-top: 20px;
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
  </style>