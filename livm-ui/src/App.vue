<template>
  <el-container class="app-layout">
    <el-header class="app-header">
      <div class="logo" @click="goHome">Life Manager</div>
      <el-menu
        mode="horizontal"
        :default-active="route.path"
        :router="true"
        class="app-menu"
      >
        <el-menu-item index="/home">
          <el-icon><House /></el-icon>
          生活首页
        </el-menu-item>
        <el-menu-item index="/dashboard">
          <el-icon><DataLine /></el-icon>
          生活看板
        </el-menu-item>
        <el-menu-item index="/kb">
          <el-icon><Notebook /></el-icon>
          知识库
        </el-menu-item>
        <el-menu-item index="/tasks">
          <el-icon><List /></el-icon>
          任务列表
        </el-menu-item>
        <el-menu-item index="/tasks/today">
          <el-icon><Calendar /></el-icon>
          今日任务
        </el-menu-item>
        <el-menu-item index="/schedules">
          <el-icon><Calendar /></el-icon>
          日程管理
        </el-menu-item>
        <el-menu-item index="/assets">
          <el-icon><Folder /></el-icon>
          个人资产库
        </el-menu-item>
        <el-sub-menu index="/finance">
          <template #title>
            <el-icon><Wallet /></el-icon>
            财务管家
          </template>
          <el-menu-item index="/finance/overview">财务概览</el-menu-item>
          <el-menu-item index="/finance/accounts">账户管理</el-menu-item>
          <el-menu-item index="/finance/records">收支记录</el-menu-item>
          <el-menu-item index="/finance/budgets">预算管理</el-menu-item>
          <el-menu-item index="/finance/reports">报表分析</el-menu-item>
        </el-sub-menu>
        <el-sub-menu index="/health">
          <template #title>
            <el-icon><TrendCharts /></el-icon>
            健康追踪
          </template>
          <el-menu-item index="/health">健康概览</el-menu-item>
          <el-menu-item index="/health/sleep">作息记录</el-menu-item>
          <el-menu-item index="/health/exercise">运动记录</el-menu-item>
          <el-menu-item index="/health/report">健康报告</el-menu-item>
        </el-sub-menu>
      </el-menu>
      <div class="header-actions">
        <el-badge :value="unreadCount" :hidden="unreadCount === 0" class="notification-badge">
          <el-button circle @click="goNotifications">
            <el-icon><Bell /></el-icon>
          </el-button>
        </el-badge>
        <el-dropdown @command="handleThemeChange">
          <el-button circle>
            <el-icon><Sunny v-if="themeStore.theme === 'light'" /><Moon v-else /></el-icon>
          </el-button>
          <template #dropdown>
            <el-dropdown-menu>
              <el-dropdown-item command="light" :disabled="themeStore.theme === 'light'">
                <el-icon><Sunny /></el-icon>
                浅色模式
              </el-dropdown-item>
              <el-dropdown-item command="dark" :disabled="themeStore.theme === 'dark'">
                <el-icon><Moon /></el-icon>
                深色模式
              </el-dropdown-item>
              <el-dropdown-item command="auto" :disabled="themeStore.theme === 'auto'">
                跟随系统
              </el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
        <!-- 用户下拉菜单（登录后显示） -->
        <UserDropdown v-if="userStore.isLoggedIn" />
      </div>
    </el-header>
    <el-main class="app-main">
      <router-view v-slot="{ Component, route }">
        <transition name="route-fade" mode="out-in">
          <keep-alive :include="cachedViews">
            <component :is="Component" :key="route.fullPath" />
          </keep-alive>
        </transition>
      </router-view>
      <GlobalLoading />
      <GlobalErrorHandler />

      <!-- 全局 AI 助手入口（右下角悬浮） -->
      <div class="ai-assistant-entry">
        <el-tooltip content="LIVM 智能助手" placement="left">
          <el-button type="primary" circle @click="showAiAssistant = true">
            <el-icon><ChatDotRound /></el-icon>
          </el-button>
        </el-tooltip>
      </div>

      <!-- AI 助手对话窗口（抽屉形式，右侧弹出） -->
      <el-drawer
        v-model="showAiAssistant"
        title="LIVM 智能助手"
        size="420px"
        :with-header="true"
        direction="rtl"
        class="ai-assistant-drawer"
      >
        <AiChatWindow />
      </el-drawer>
    </el-main>
  </el-container>
</template>

<script setup lang="ts">
import { onMounted, ref, onUnmounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Calendar, DataLine, House, List, Notebook, Wallet, TrendCharts, Folder, Moon, Sunny, Bell, ChatDotRound } from '@element-plus/icons-vue'
import GlobalLoading from '@/components/GlobalLoading.vue'
import GlobalErrorHandler from '@/components/GlobalErrorHandler.vue'
import UserDropdown from '@/components/UserDropdown.vue'
import AiChatWindow from '@/components/AiChatWindow.vue'
import { useThemeStore } from '@/stores/theme'
import { useUserStore } from '@/stores/user'
import { getUnreadCount } from '@/api/notification'

const route = useRoute()
const router = useRouter()
const themeStore = useThemeStore()
const userStore = useUserStore()
const unreadCount = ref(0)
let timer: number | null = null
const showAiAssistant = ref(false)

onMounted(() => {
  // 初始化主题
  themeStore.applyTheme(themeStore.theme)
  // 只有在已登录时才加载未读通知数量
  if (userStore.isLoggedIn) {
    loadUnreadCount()
    startPolling()
  }
})

onUnmounted(() => {
  stopPolling()
})

// 监听登录状态变化，登录后启动定时器，登出后停止定时器
watch(() => userStore.isLoggedIn, (isLoggedIn) => {
  if (isLoggedIn) {
    // 登录后加载未读数量并启动定时器
    loadUnreadCount()
    startPolling()
  } else {
    // 登出后停止定时器并清空未读数量
    stopPolling()
    unreadCount.value = 0
  }
})

// 启动轮询
function startPolling() {
  // 如果已经有定时器在运行，先停止
  stopPolling()
  // 只有在已登录时才启动定时器
  if (userStore.isLoggedIn && !timer) {
    timer = window.setInterval(() => {
      // 每次轮询前都检查登录状态
      if (userStore.isLoggedIn) {
        loadUnreadCount()
      } else {
        // 如果未登录，停止轮询
        stopPolling()
        unreadCount.value = 0
      }
    }, 30000)
  }
}

// 停止轮询
function stopPolling() {
  if (timer) {
    clearInterval(timer)
    timer = null
  }
}

async function loadUnreadCount() {
  // 如果未登录，直接返回，避免发送请求
  if (!userStore.isLoggedIn) {
    stopPolling()
    unreadCount.value = 0
    return
  }
  
  try {
    const count = await getUnreadCount()
    unreadCount.value = count || 0
  } catch (error: any) {
    // 如果是401错误（未认证），停止定时器并清空未读数量
    if (error?.response?.status === 401 || error?.code === 401) {
      stopPolling()
      unreadCount.value = 0
      // 更新用户状态为未登录
      if (userStore.isLoggedIn) {
        userStore.logout()
      }
    }
    // 其他错误静默失败，不影响主功能
  }
}

function goNotifications() {
  router.push('/notifications')
}

// 缓存的页面组件（按路由 name）
const cachedViews = [
  'Home',
  'Dashboard',
  'KnowledgeBase',
  'TodayTasks',
  'TaskList',
  'ScheduleList',
  'FinanceAccount',
  'FinanceRecord',
  'FinanceBudget',
  'FinanceReport',
  'HealthHome',
  'HealthSleep',
  'HealthExercise',
  'HealthReport',
  'AssetLibrary',
]

const goHome = () => {
  router.push('/home')
}

const handleThemeChange = (command: string) => {
  themeStore.applyTheme(command as 'light' | 'dark' | 'auto')
}
</script>

<style scoped>
.app-layout {
  min-height: 100vh;
}

.app-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 24px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.08);
  background: rgba(255, 255, 255, 0.85);
  backdrop-filter: blur(10px);
}

.logo {
  font-size: 18px;
  font-weight: 600;
  cursor: pointer;
  color: #303133;
  margin-right: 24px;
}

.app-menu {
  flex: 1;
}

.app-main {
  padding: 16px;
  background: #f5f7fa;
}

.ai-assistant-entry {
  position: fixed;
  right: 24px;
  bottom: 24px;
  z-index: 3000;
}

/* AI 助手抽屉：去掉默认 body padding，让聊天区域铺满整个弹窗 */
:deep(.ai-assistant-drawer .el-drawer__body) {
  padding: 0;
  overflow: hidden;
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}

.notification-badge {
  margin-right: 8px;
}

/* 深色模式适配 */
:root.dark {
  --lm-color-bg: #1a1a1a;
  --lm-color-text-main: #e5e5e5;
  --lm-color-text-muted: #a0a0a0;
}

:root.dark .app-header {
  background: rgba(26, 26, 26, 0.85);
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.3);
}

:root.dark .app-main {
  background: #1a1a1a;
}

:root.dark .logo {
  color: #e5e5e5;
}
</style>
