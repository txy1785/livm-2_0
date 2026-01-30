<!-- 统计卡片组件 -->
<template>
  <el-card :class="['stat-card', 'card-hover-zoom', `stat-card-${type}`]" shadow="never">
    <div class="stat-content">
      <div class="stat-icon">
        <el-icon :size="28">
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
    Notebook 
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
    note: Notebook
  }
  
  const icon = iconMap[props.type]
  </script>
  
  <style scoped>
  /* 说明：hover 动效交给全局 .card-hover-zoom；这里只负责皮肤 */
  .stat-card :deep(.el-card__body) {
    padding: 10px 14px;
  }

  .stat-card-pending {
    background: linear-gradient(135deg, #60a5fa, #34d399);
    color: #fff;
  }
  
  .stat-card-overdue {
    background: linear-gradient(135deg, #fb7185, #fb923c);
    color: #fff;
  }
  
  .stat-card-schedule {
    background: linear-gradient(135deg, #34d399, #22c55e);
    color: #fff;
  }
  
  .stat-card-note {
    background: linear-gradient(135deg, #fbbf24, #f97316);
    color: #fff;
  }
  
  .stat-content {
    display: flex;
    align-items: center;
    gap: 10px;
  }
  
  .stat-icon {
    width: 32px;
    height: 32px;
    border-radius: 12px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: rgba(255, 255, 255, 0.22);
    color: rgba(255, 255, 255, 0.95);
  }
  
  .stat-info {
    flex: 1;
  }
  
  .stat-value {
    font-size: 22px;
    font-weight: 700;
    line-height: 1;
    margin-bottom: 6px;
  }
  
  .stat-label {
    font-size: 13px;
    color: rgba(255, 255, 255, 0.9);
  }
  </style>