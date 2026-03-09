<template>
  <div class="page-shell">
    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="page-header">
          <div class="header-left">
            <h2 class="page-title">通知中心</h2>
            <el-tag v-if="unreadCount > 0" type="danger" size="small" class="count-tag">
              {{ unreadCount }} 条未读
            </el-tag>
          </div>
          <div class="header-actions">
            <el-button @click="handleCheckOverdueTasks" type="warning" plain>
              <el-icon><Refresh /></el-icon>
              检查逾期任务
            </el-button>
            <el-button v-if="unreadCount > 0" type="primary" @click="handleMarkAllRead">
              全部标记为已读
            </el-button>
          </div>
        </div>

        <div class="filter-card">
          <el-form :inline="true" :model="query">
            <el-form-item label="状态">
              <el-select v-model="query.isRead" placeholder="全部" clearable style="width: 120px">
                <el-option label="未读" :value="0" />
                <el-option label="已读" :value="1" />
              </el-select>
            </el-form-item>

            <el-form-item label="类型">
              <el-select v-model="query.type" placeholder="全部" clearable style="width: 120px">
                <el-option label="任务提醒" :value="1" />
                <el-option label="日程提醒" :value="2" />
                <el-option label="系统消息" :value="3" />
              </el-select>
            </el-form-item>

            <el-form-item>
              <el-button type="primary" @click="handleSearch">查询</el-button>
              <el-button @click="handleReset">重置</el-button>
            </el-form-item>
          </el-form>
        </div>
      </template>

      <div v-loading="loading" class="notification-list">
        <div v-if="notifications.length === 0" class="empty-state">
          <el-empty description="暂无通知" />
        </div>

        <div
          v-for="notification in notifications"
          :key="notification.id"
          class="notification-item"
          :class="{ 'is-unread': notification.isRead === 0 }"
          @click="handleNotificationClick(notification)"
        >
          <div class="notification-icon">
            <el-icon v-if="notification.notificationType === 1" color="#2563eb"><List /></el-icon>
            <el-icon v-else-if="notification.notificationType === 2" color="#059669"><Calendar /></el-icon>
            <el-icon v-else color="#d97706"><Bell /></el-icon>
          </div>

          <div class="notification-content">
            <div class="notification-title">
              {{ notification.title }}
              <el-tag v-if="notification.isRead === 0" type="danger" size="small" class="unread-tag">未读</el-tag>
            </div>
            <div class="notification-text">{{ notification.content }}</div>
            <div class="notification-time">{{ formatDateTime(notification.createTime) }}</div>
          </div>

          <div class="notification-actions">
            <el-button v-if="notification.isRead === 0" type="primary" link size="small" @click.stop="handleMarkRead(notification)">
              标记已读
            </el-button>
            <el-button type="danger" link size="small" @click.stop="handleDelete(notification)">
              删除
            </el-button>
          </div>
        </div>
      </div>

      <div class="pagination-bar" v-if="total > 0">
        <el-pagination
          background
          layout="prev, pager, next, jumper, ->, total"
          :current-page="pageNum"
          :page-size="pageSize"
          :total="total"
          @current-change="handlePageChange"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { List, Calendar, Bell, Refresh } from '@element-plus/icons-vue'
import type { Notification } from '@/api/notification'
import {
  pageNotifications,
  getUnreadCount,
  markAsRead,
  markAllAsRead,
  deleteNotification,
  checkOverdueTasks,
} from '@/api/notification'

const loading = ref(false)
const notifications = ref<Notification[]>([])
const pageNum = ref(1)
const pageSize = ref(10)
const total = ref(0)
const unreadCount = ref(0)

const query = reactive({
  isRead: undefined as number | undefined,
  type: undefined as number | undefined,
})

async function loadData() {
  loading.value = true
  try {
    const res: any = await pageNotifications(pageNum.value, pageSize.value, query.isRead, query.type)
    notifications.value = res?.records || []
    total.value = res?.total || 0
    await loadUnreadCount()
  } catch (error: any) {
    ElMessage.error(error.message || '加载通知失败')
  } finally {
    loading.value = false
  }
}

async function loadUnreadCount() {
  try {
    const count = await getUnreadCount()
    unreadCount.value = count || 0
  } catch (error) {
    console.error('加载未读数量失败', error)
  }
}

function handleSearch() {
  pageNum.value = 1
  loadData()
}

function handleReset() {
  query.isRead = undefined
  query.type = undefined
  pageNum.value = 1
  loadData()
}

function handlePageChange(page: number) {
  pageNum.value = page
  loadData()
}

async function handleNotificationClick(notification: Notification) {
  if (notification.isRead === 0) {
    await handleMarkRead(notification)
  }
}

async function handleMarkRead(notification: Notification) {
  try {
    await markAsRead(notification.id)
    notification.isRead = 1
    await loadUnreadCount()
    ElMessage.success('已标记为已读')
  } catch (error: any) {
    ElMessage.error(error.message || '操作失败')
  }
}

async function handleMarkAllRead() {
  try {
    await markAllAsRead()
    ElMessage.success('已全部标记为已读')
    await loadData()
  } catch (error: any) {
    ElMessage.error(error.message || '操作失败')
  }
}

async function handleCheckOverdueTasks() {
  try {
    await checkOverdueTasks()
    ElMessage.success('检查完成，已创建逾期任务通知')
    await loadData()
  } catch (error: any) {
    ElMessage.error(error.message || '检查失败')
  }
}

async function handleDelete(notification: Notification) {
  try {
    await ElMessageBox.confirm('确定要删除这条通知吗？', '提示', { type: 'warning' })
    await deleteNotification(notification.id)
    ElMessage.success('删除成功')
    loadData()
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
  }
}

function formatDateTime(dateTime: string): string {
  if (!dateTime) return ''
  const date = new Date(dateTime)
  const now = new Date()
  const diff = now.getTime() - date.getTime()
  const minutes = Math.floor(diff / 60000)
  const hours = Math.floor(minutes / 60)
  const days = Math.floor(hours / 24)

  if (minutes < 1) return '刚刚'
  if (minutes < 60) return `${minutes}分钟前`
  if (hours < 24) return `${hours}小时前`
  if (days < 7) return `${days}天前`

  return date.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  })
}

onMounted(() => {
  loadData()
})
</script>

<style scoped>
.page-shell { padding: 4px; }
.panel-card { border-radius: 14px; border: 1px solid #e5e7eb; }
.page-header { display: flex; justify-content: space-between; align-items: center; gap: 16px; }
.header-left { display: flex; align-items: center; gap: 10px; }
.page-title { margin: 0; font-size: 22px; color: #0f172a; }
.filter-card { margin-top: 16px; padding: 14px 14px 0; border-radius: 12px; background: #f8fafc; border: 1px solid #e5e7eb; }
.notification-list { min-height: 320px; }
.empty-state { padding: 40px 0; }
.notification-item { display: flex; padding: 16px; margin-bottom: 12px; border: 1px solid #e5e7eb; border-radius: 12px; cursor: pointer; transition: all 0.2s ease; background: #fff; }
.notification-item:hover { border-color: #bfdbfe; box-shadow: 0 4px 18px rgba(37, 99, 235, 0.08); }
.notification-item.is-unread { background: #f8fbff; border-color: #93c5fd; }
.notification-icon { width: 40px; height: 40px; display: flex; align-items: center; justify-content: center; margin-right: 12px; font-size: 20px; border-radius: 10px; background: #f8fafc; }
.notification-content { flex: 1; }
.notification-title { font-size: 16px; font-weight: 600; color: #0f172a; margin-bottom: 8px; display: flex; align-items: center; }
.unread-tag, .count-tag { margin-left: 8px; }
.notification-text { font-size: 14px; color: #475569; margin-bottom: 8px; line-height: 1.6; }
.notification-time { font-size: 12px; color: #94a3b8; }
.notification-actions { display: flex; flex-direction: column; gap: 8px; margin-left: 12px; }
.pagination-bar { margin-top: 20px; display: flex; justify-content: flex-end; }
@media (max-width: 768px){ .page-header{flex-direction:column;align-items:flex-start;} .header-actions{width:100%;display:flex;gap:8px;flex-wrap:wrap;} .notification-item{flex-direction:column;} .notification-actions{margin-left:0;margin-top:10px;flex-direction:row;} }
</style>
