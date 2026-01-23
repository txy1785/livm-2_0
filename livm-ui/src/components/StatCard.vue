<!-- 统计卡片组件 -->
<template>
    <el-card :class="['stat-card', `stat-card-${type}`]" shadow="hover">
      <div class="stat-content">
        <div class="stat-icon">
          <el-icon :size="40">
            <component :is="icon" />
          </el-icon>
        </div>
        <div class="stat-info">
          <div class="stat-value">{{ value }}</div>
          <div class="stat-label">{{ label }}</div>
        </div>
      </div>
    </el-card>
  </template>
  
  <script setup lang="ts">
  import { 
    List, 
    Warning, 
    Calendar, 
    Document 
  } from '@element-plus/icons-vue'
  
  interface Props {
    type: 'pending' | 'overdue' | 'schedule' | 'note'
    value: number
    label: string
  }
  
  const props = defineProps<Props>()
  
  const iconMap = {
    pending: List,
    overdue: Warning,
    schedule: Calendar,
    note: Document
  }
  
  const icon = iconMap[props.type]
  </script>
  
  <style scoped>
  .stat-card {
    border-radius: 8px;
    transition: all 0.3s;
  }
  
  .stat-card:hover {
    transform: translateY(-4px);
    box-shadow: 0 8px 16px rgba(0, 0, 0, 0.1);
  }
  
  .stat-card-pending {
    border-left: 4px solid #409eff;
  }
  
  .stat-card-overdue {
    border-left: 4px solid #f56c6c;
  }
  
  .stat-card-schedule {
    border-left: 4px solid #67c23a;
  }
  
  .stat-card-note {
    border-left: 4px solid #e6a23c;
  }
  
  .stat-content {
    display: flex;
    align-items: center;
    gap: 16px;
  }
  
  .stat-icon {
    color: #909399;
  }
  
  .stat-info {
    flex: 1;
  }
  
  .stat-value {
    font-size: 32px;
    font-weight: 600;
    color: #303133;
    line-height: 1;
    margin-bottom: 8px;
  }
  
  .stat-label {
    font-size: 14px;
    color: #909399;
  }
  </style>