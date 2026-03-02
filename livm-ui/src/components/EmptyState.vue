<template>
  <div class="empty-state">
    <div class="empty-icon">
      <el-icon :size="iconSize">
        <component :is="icon" />
      </el-icon>
    </div>
    <div class="empty-content">
      <h3 class="empty-title">{{ title }}</h3>
      <p class="empty-description">{{ description }}</p>
      <div v-if="actionText" class="empty-actions">
        <el-button type="primary" @click="handleAction">
          {{ actionText }}
        </el-button>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import {
  Document,
  Calendar,
  Notebook,
  Folder,
  List,
  Wallet,
  TrendCharts,
} from '@element-plus/icons-vue'

interface Props {
  type?: 'task' | 'schedule' | 'note' | 'asset' | 'finance' | 'health' | 'default'
  title?: string
  description?: string
  actionText?: string
  iconSize?: number
}

const props = withDefaults(defineProps<Props>(), {
  type: 'default',
  title: '',
  description: '',
  actionText: '',
  iconSize: 64,
})

const emit = defineEmits<{
  action: []
}>()

// 根据类型设置默认值
const icon = computed(() => {
  const iconMap = {
    task: List,
    schedule: Calendar,
    note: Notebook,
    asset: Folder,
    finance: Wallet,
    health: TrendCharts,
    default: Document,
  }
  return iconMap[props.type] || Document
})

const defaultTitle = computed(() => {
  const titleMap = {
    task: '还没有任务',
    schedule: '还没有日程',
    note: '还没有笔记',
    asset: '还没有文件',
    finance: '还没有财务记录',
    health: '还没有健康记录',
    default: '暂无数据',
  }
  return props.title || titleMap[props.type] || '暂无数据'
})

const defaultDescription = computed(() => {
  const descMap = {
    task: '创建你的第一个任务，开始规划今天的工作吧',
    schedule: '添加你的第一个日程，让时间安排更有序',
    note: '写下你的第一篇笔记，记录生活中的点滴',
    asset: '上传你的第一个文件，开始建立个人资产库',
    finance: '记录你的第一笔收支，开始管理财务',
    health: '记录你的健康数据，开始追踪身体状况',
    default: '暂无相关数据',
  }
  return props.description || descMap[props.type] || '暂无相关数据'
})

const defaultActionText = computed(() => {
  const actionMap = {
    task: '创建任务',
    schedule: '新建日程',
    note: '新建笔记',
    asset: '上传文件',
    finance: '记录收支',
    health: '记录数据',
    default: '',
  }
  return props.actionText || actionMap[props.type] || ''
})

const title = computed(() => defaultTitle.value)
const description = computed(() => defaultDescription.value)
const actionText = computed(() => defaultActionText.value)

function handleAction() {
  emit('action')
}
</script>

<style scoped>
.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 60px 20px;
  text-align: center;
  animation: fadeInUp 0.4s ease-out;
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.empty-icon {
  margin-bottom: 24px;
  color: #c0c4cc;
  animation: float 3s ease-in-out infinite;
}

@keyframes float {
  0%, 100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(-10px);
  }
}

.empty-content {
  max-width: 400px;
}

.empty-title {
  margin: 0 0 12px 0;
  font-size: 18px;
  font-weight: 600;
  color: #303133;
}

.empty-description {
  margin: 0 0 24px 0;
  font-size: 14px;
  color: #909399;
  line-height: 1.6;
}

.empty-actions {
  display: flex;
  justify-content: center;
  gap: 12px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .empty-state {
    padding: 40px 16px;
  }

  .empty-title {
    font-size: 16px;
  }

  .empty-description {
    font-size: 13px;
  }
}
</style>
