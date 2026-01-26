<!-- 今日日程时间轴组件 -->
<template>
    <el-card shadow="never">
      <template #header>
        <div class="timeline-header">
          <span>今日日程</span>
          <el-button 
            type="primary" 
            size="small" 
            @click="handleViewAll"
          >
            查看全部
          </el-button>
        </div>
      </template>
  
      <div v-loading="loading">
        <el-empty 
          v-if="!loading && schedules.length === 0" 
          description="今日暂无日程"
        />
        
        <el-timeline v-else>
          <el-timeline-item
            v-for="schedule in schedules"
            :key="schedule.id"
            :timestamp="formatTime(schedule.startTime)"
            placement="top"
          >
            <el-card shadow="hover">
              <div class="schedule-item">
                <div class="schedule-title">{{ schedule.title }}</div>
                <div class="schedule-meta">
                  <el-icon><Clock /></el-icon>
                  <span>{{ formatDateTime(schedule.startTime) }} - {{ formatDateTime(schedule.endTime) }}</span>
                </div>
                <div v-if="schedule.location" class="schedule-location">
                  <el-icon><Location /></el-icon>
                  <span>{{ schedule.location }}</span>
                </div>
              </div>
            </el-card>
          </el-timeline-item>
        </el-timeline>
      </div>
    </el-card>
  </template>
  
  <script setup lang="ts">
  import { ref, onMounted } from 'vue'
  import { useRouter } from 'vue-router'
  import { Clock, Location } from '@element-plus/icons-vue'
  import { ElMessage } from 'element-plus'
  import { getSchedulesByDate } from '@/api/schedule'
  
  const router = useRouter()
  
  const loading = ref(false)
  const schedules = ref<any[]>([])
  
  // 加载今日日程
  async function loadTodaySchedules() {
    loading.value = true
    try {
      const today = new Date().toISOString().split('T')[0] // YYYY-MM-DD
      const res = await getSchedulesByDate(today)
      schedules.value = Array.isArray(res) ? res : []
    } catch (error: any) {
      ElMessage.error(error.message || '加载今日日程失败')
      schedules.value = []
    } finally {
      loading.value = false
    }
  }
  
  // 格式化时间（用于时间轴时间戳）
  function formatTime(dateTime: string): string {
    const date = new Date(dateTime)
    const hours = String(date.getHours()).padStart(2, '0')
    const minutes = String(date.getMinutes()).padStart(2, '0')
    return `${hours}:${minutes}`
  }
  
  // 格式化日期时间（用于显示）
  function formatDateTime(dateTime: string): string {
    const date = new Date(dateTime)
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    const hours = String(date.getHours()).padStart(2, '0')
    const minutes = String(date.getMinutes()).padStart(2, '0')
    return `${month}-${day} ${hours}:${minutes}`
  }
  
  // 查看全部
  function handleViewAll() {
    router.push('/schedules')
  }
  
  onMounted(() => {
    loadTodaySchedules()
  })
  </script>
  
  <style scoped>
  .timeline-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  
  .schedule-item {
    padding: 8px 0;
  }
  
  .schedule-title {
    font-size: 16px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 8px;
  }
  
  .schedule-meta,
  .schedule-location {
    display: flex;
    align-items: center;
    gap: 6px;
    color: #909399;
    font-size: 13px;
    margin-top: 6px;
  }
  </style>