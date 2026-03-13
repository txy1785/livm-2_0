<!-- 任务卡片组件 -->
<template>
    <el-card 
      :class="['task-card', { 'task-overdue': task.overdue }]" 
      shadow="hover"
      @click="handleClick"
    >
      <template #header>
        <div class="task-header">
          <span class="task-title">{{ task.taskName }}</span>
          <div class="task-tags">
            <!-- 优先级标签 -->
            <el-tag 
              :type="getPriorityType(task.priority)" 
              size="small"
            >
              {{ task.priorityName }}
            </el-tag>
            <!-- 任务类型标签 -->
            <el-tag 
              type="info" 
              size="small"
            >
              {{ task.taskTypeName }}
            </el-tag>
            <!-- 逾期标签 -->
            <el-tag 
              v-if="task.overdue" 
              type="danger" 
              size="small"
            >
              已逾期
            </el-tag>
          </div>
        </div>
      </template>
  
      <div class="task-content">
        <p class="task-desc" v-if="task.taskDesc">
          {{ task.taskDesc }}
        </p>
        
        <div class="task-meta">
          <el-icon><Clock /></el-icon>
          <span v-if="task.deadline || task.endTime">
            {{ formatDateTime(task.deadline || task.endTime) }}
          </span>
          <span v-else class="text-muted">无截止时间</span>
        </div>
  
        <div class="task-status">
          <el-tag 
            :type="getStatusType(task.status)" 
            size="small"
          >
            {{ getStatusName(task.status) }}
          </el-tag>
        </div>

        <div class="task-actions" v-if="task.status !== 2">
          <el-button class="complete-btn" size="small" type="success" @click.stop="handleComplete">完成</el-button>
        </div>
      </div>
    </el-card>
  </template>
  
  <script setup lang="ts">
  import { Clock } from '@element-plus/icons-vue'
  
  interface Task {
    id: number
    taskName: string
    taskDesc?: string
    taskType: number
    taskTypeName: string
    priority: number
    priorityName: string
    status: number
    startTime?: string
    endTime?: string
    deadline?: string
    createTime: string
    overdue: boolean
  }
  
  const props = defineProps<{
    task: Task
  }>()
  
  const emit = defineEmits<{
    (e: 'click', task: Task): void
    (e: 'complete', task: Task): void
  }>()
  
  function handleClick() {
    emit('click', props.task)
  }

  function handleComplete() {
    emit('complete', props.task)
  }
  
  /**
   * 获取优先级标签类型
   * 1-高（danger红色），2-中（warning橙色），3-低（info灰色）
   */
  function getPriorityType(priority: number): string {
    switch (priority) {
      case 1:
        return 'danger'
      case 2:
        return 'warning'
      case 3:
        return 'info'
      default:
        return 'info'
    }
  }
  
  /**
   * 获取状态标签类型
   * 0-待办（info），1-进行中（warning），2-已完成（success）
   */
  function getStatusType(status: number): string {
    switch (status) {
      case 0:
        return 'info'
      case 1:
        return 'warning'
      case 2:
        return 'success'
      default:
        return 'info'
    }
  }
  
  /**
   * 获取状态名称
   */
  function getStatusName(status: number): string {
    switch (status) {
      case 0:
        return '待办'
      case 1:
        return '进行中'
      case 2:
        return '已完成'
      default:
        return '未知'
    }
  }
  
  /**
   * 格式化日期时间
   */
  function formatDateTime(dateTime: string): string {
    const date = new Date(dateTime)
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    const hours = String(date.getHours()).padStart(2, '0')
    const minutes = String(date.getMinutes()).padStart(2, '0')
    return `${year}-${month}-${day} ${hours}:${minutes}`
  }
  </script>
  
  <style scoped>
  .task-card {
  margin-bottom: 8px;
    cursor: pointer;
    transition: all 0.3s;
  }
  
  .task-card:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
  }
  
  .task-card.task-overdue {
    border-left: 4px solid #f56c6c;
  }
  
  .task-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  
  .task-title {
    font-weight: 600;
  font-size: 14px;
    color: #303133;
  }
  
  .task-tags {
    display: flex;
    gap: 8px;
  }
  
  .task-content {
  margin-top: 8px;
  }
  
  .task-desc {
    color: #606266;
  font-size: 13px;
  margin-bottom: 6px;
    line-height: 1.5;
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
  }
  
  .task-meta {
    display: flex;
    align-items: center;
    gap: 6px;
    color: #909399;
    font-size: 13px;
    margin-bottom: 8px;
  }
  
  .text-muted {
    color: #c0c4cc;
  }
  
  .task-status {
  margin-top: 4px;
  }

  .task-actions {
    margin-top: 10px;
    display: flex;
    justify-content: flex-end;
  }

  .complete-btn {
    border-radius: 10px;
    padding: 6px 14px;
  }
  </style>