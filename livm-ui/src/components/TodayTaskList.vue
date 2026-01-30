<!-- 今日任务清单组件 -->
<template>
    <el-card shadow="never">
      <template #header>
        <div class="task-list-header">
          <span>今日任务</span>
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
        <template v-if="!loading">
          <el-empty 
            v-if="todayTasks.length === 0 && overdueTasks.length === 0" 
            description="今日暂无任务"
          />
          
          <template v-else>
            <div v-if="todayTasks.length > 0" class="task-list">
              <TaskCard
                v-for="task in todayTasks.slice(0, 5)"
                :key="task.id"
                :task="task"
                @click="handleTaskClick"
              />
            </div>
            <div v-if="overdueTasks.length > 0" class="task-list overdue-list">
              <TaskCard
                v-for="task in overdueTasks.slice(0, 3)"
                :key="task.id"
                :task="task"
                @click="handleTaskClick"
              />
            </div>
          </template>
        </template>
      </div>
    </el-card>
  </template>
  
  <script setup lang="ts">
  import { ref, onMounted } from 'vue'
  import { ElMessage } from 'element-plus'
  import TaskCard from '@/components/TaskCard.vue'
  import { getTodayTasks } from '@/api/task'
  import { useRouter } from 'vue-router'
  
  const router = useRouter()
  const loading = ref(false)
  const todayTasks = ref<any[]>([])
  const overdueTasks = ref<any[]>([])
  
  // 加载今日任务
  async function loadTodayTasks() {
    loading.value = true
    try {
      const res = await getTodayTasks()
      const list = Array.isArray(res) ? res : []
      const start = new Date()
      start.setHours(0, 0, 0, 0)
      const end = new Date()
      end.setHours(23, 59, 59, 999)

      const today: any[] = []
      const overdue: any[] = []

      for (const t of list) {
        const endTime = t.endTime ? new Date(t.endTime) : null
        const isToday = endTime && endTime >= start && endTime <= end
        if (isToday || t.status === 1) {
          today.push(t)
        } else if (t.overdue) {
          overdue.push(t)
        }
      }
      todayTasks.value = today
      overdueTasks.value = overdue
    } catch (error: any) {
      ElMessage.error(error.message || '加载今日任务失败')
      todayTasks.value = []
      overdueTasks.value = []
    } finally {
      loading.value = false
    }
  }
  
  // 任务卡片点击
  function handleTaskClick(task: any) {
    router.push({ path: '/tasks', query: { taskId: task.id } })
  }
  
  // 查看全部
  function handleViewAll() {
    // TODO: 跳转到任务列表页
    ElMessage.info('跳转到任务列表页')
    router.push('/tasks')
  }
  
  onMounted(() => {
    loadTodayTasks()
  })
  </script>
  
  <style scoped>
  .task-list-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  
  .task-list {
    display: flex;
    flex-direction: column;
  gap: 8px;
  max-height: 360px;
  overflow-y: auto;
  padding-right: 4px;
  }

.overdue-list {
  margin-top: 8px;
}
  </style>