<template>
    <div class="today-tasks-page">
      <el-card shadow="never">
        <template #header>
          <div class="page-header">
            <h2>今日任务</h2>
            <el-button type="primary" @click="handleRefresh">
              <el-icon><Refresh /></el-icon>
              刷新
            </el-button>
          </div>
        </template>
  
        <div v-loading="loading" class="tasks-container">
          <!-- 空状态 -->
          <el-empty 
            v-if="!loading && tasks.length === 0" 
            description="今日暂无任务"
          />
  
          <!-- 任务卡片列表 -->
          <div v-else class="tasks-grid">
            <TaskCard
              v-for="task in tasks"
              :key="task.id"
              :task="task"
              @click="handleTaskClick"
            />
          </div>
        </div>
      </el-card>
    </div>
  </template>
  
  <script setup lang="ts">
  import { ref, onMounted } from 'vue'
  import { useRouter } from 'vue-router'
  import { ElMessage } from 'element-plus'
  import { Refresh } from '@element-plus/icons-vue'
  import TaskCard from '@/components/TaskCard.vue'
  import { getTodayTasks } from '@/api/task'
  
  const router = useRouter()
  
  const loading = ref(false)
  const tasks = ref<any[]>([])
  
  // 加载今日任务
  async function loadTodayTasks() {
    loading.value = true
    try {
      const res = await getTodayTasks()
      // 响应拦截器已返回 res.data，所以这里 res 就是数组
      tasks.value = Array.isArray(res) ? res : []
    } catch (error: any) {
      ElMessage.error(error.message || '加载今日任务失败')
      tasks.value = []
    } finally {
      loading.value = false
    }
  }
  
  // 刷新
  function handleRefresh() {
    loadTodayTasks()
  }
  
  // 任务卡片点击
  function handleTaskClick(task: any) {
    router.push({ path: '/tasks', query: { taskId: task.id } })
  }
  
  onMounted(() => {
    loadTodayTasks()
  })
  </script>
  
  <style scoped>
  .today-tasks-page {
    padding: 20px;
  }
  
  .page-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  
  .page-header h2 {
    margin: 0;
    font-size: 20px;
    color: #303133;
  }
  
  .tasks-container {
    min-height: 200px;
  }
  
  .tasks-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
    gap: 16px;
  }
  
  @media (max-width: 768px) {
    .tasks-grid {
      grid-template-columns: 1fr;
    }
  }
  </style>