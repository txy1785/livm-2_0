<template>
  <div v-if="isLoginPage" class="login-layout">
    <router-view />
    <GlobalLoading />
    <GlobalErrorHandler />
  </div>

  <div v-else class="dashboard-shell">
    <button class="mobile-menu-btn" @click="mobileOpen = !mobileOpen">{{ mobileOpen ? '✕' : '☰' }}</button>
    <div v-if="mobileOpen" class="mobile-mask" @click="mobileOpen = false"></div>

    <aside class="dashboard-sidebar" :class="{ 'mobile-open': mobileOpen }">
      <div class="sidebar-inner">
        <div class="sidebar-logo" @click="goHome">
          <div class="logo-icon">☀</div>
          <span class="logo-text">生活管理</span>
        </div>

        <nav class="sidebar-nav">
          <button
            v-for="item in navItems"
            :key="item.path"
            class="nav-item"
            :class="{ active: isActive(item.path) }"
            @click="go(item.path)"
          >
            <el-icon class="nav-icon"><component :is="item.icon" /></el-icon>
            <span>{{ item.label }}</span>
          </button>
        </nav>

        <div class="sidebar-footer">让每一天都井井有条</div>
      </div>
    </aside>

    <div class="dashboard-main-wrap">
      <header class="dashboard-topbar">
        <div class="topbar-title">{{ pageTitle }}</div>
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
                <el-dropdown-item command="light" :disabled="themeStore.theme === 'light'">浅色模式</el-dropdown-item>
                <el-dropdown-item command="dark" :disabled="themeStore.theme === 'dark'">深色模式</el-dropdown-item>
                <el-dropdown-item command="auto" :disabled="themeStore.theme === 'auto'">跟随系统</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
          <UserDropdown v-if="userStore.isLoggedIn" />
        </div>
      </header>

      <main class="dashboard-main">
        <router-view v-slot="{ Component, route }">
          <transition name="route-fade" mode="out-in">
            <keep-alive :include="cachedViews">
              <component :is="Component" :key="route.fullPath" />
            </keep-alive>
          </transition>
        </router-view>
      </main>

      <GlobalLoading />
      <GlobalErrorHandler />

      <div class="ai-assistant-entry">
        <el-tooltip content="LIVM 智能助手" placement="left">
          <el-button type="primary" circle @click="showAiAssistant = true">
            <el-icon><ChatDotRound /></el-icon>
          </el-button>
        </el-tooltip>
      </div>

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
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import {
  House,
  Calendar,
  DataLine,
  List,
  Notebook,
  Wallet,
  TrendCharts,
  Folder,
  Moon,
  Sunny,
  Bell,
  ChatDotRound,
} from '@element-plus/icons-vue'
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
const showAiAssistant = ref(false)
const mobileOpen = ref(false)
const isLoginPage = computed(() => route.path === '/login')
let timer: number | null = null

const navItems = [
  { path: '/home', label: '概览', icon: House },
  { path: '/tasks', label: '任务列表', icon: List },
  { path: '/schedules', label: '日程日历', icon: Calendar },
  { path: '/finance/overview', label: '记账理财', icon: Wallet },
  { path: '/habits', label: '习惯追踪', icon: TrendCharts },
  // 健康记录，后续又需要就启用
  // { path: '/health', label: '健康记录', icon: TrendCharts },
  { path: '/kb', label: '知识库', icon: Notebook },
  { path: '/assets', label: '个人资产库', icon: Folder },
  { path: '/dashboard', label: '生活看板', icon: DataLine },
]

const pageTitle = computed(() => (route.meta.title as string) || '生活管理')

const isActive = (path: string) => {
  if (path === '/tasks') {
    return route.path === path
  }
  return route.path === path || route.path.startsWith(path + '/')
}

const go = (path: string) => {
  router.push(path)
  mobileOpen.value = false
}

const goHome = () => go('/home')

function goNotifications() {
  router.push('/notifications')
}

onMounted(() => {
  themeStore.applyTheme(themeStore.theme)
  if (userStore.isLoggedIn && !isLoginPage.value) {
    loadUnreadCount()
    startPolling()
  }
})

onUnmounted(() => {
  stopPolling()
})

watch(() => route.fullPath, () => {
  mobileOpen.value = false
})

watch(() => userStore.isLoggedIn, (isLoggedIn) => {
  if (isLoggedIn && !isLoginPage.value) {
    loadUnreadCount()
    startPolling()
  } else {
    stopPolling()
    unreadCount.value = 0
  }
})

watch(isLoginPage, (onLoginPage) => {
  if (onLoginPage) {
    stopPolling()
    unreadCount.value = 0
  } else if (userStore.isLoggedIn) {
    loadUnreadCount()
    startPolling()
  }
})

function startPolling() {
  stopPolling()
  if (userStore.isLoggedIn && !timer) {
    timer = window.setInterval(() => {
      if (userStore.isLoggedIn) {
        loadUnreadCount()
      } else {
        stopPolling()
        unreadCount.value = 0
      }
    }, 30000)
  }
}

function stopPolling() {
  if (timer) {
    clearInterval(timer)
    timer = null
  }
}

async function loadUnreadCount() {
  if (!userStore.isLoggedIn) {
    stopPolling()
    unreadCount.value = 0
    return
  }
  try {
    const count = await getUnreadCount()
    unreadCount.value = count || 0
  } catch (error: any) {
    if (error?.response?.status === 401 || error?.code === 401) {
      stopPolling()
      unreadCount.value = 0
      if (userStore.isLoggedIn) {
        userStore.logout()
      }
    }
  }
}

const cachedViews = [
  'Home',
  'Dashboard',
  'KnowledgeBase',
  'TodayTasks',
  'TaskList',
  'ScheduleList',
  'FinanceOverview',
  'FinanceAccount',
  'FinanceRecord',
  'FinanceBudget',
  'FinanceReport',
  'HabitCheckin',
  'HealthHome',
  'HealthSleep',
  'HealthExercise',
  'HealthReport',
  'AssetLibrary',
]

const handleThemeChange = (command: string) => {
  themeStore.applyTheme(command as 'light' | 'dark' | 'auto')
}
</script>

<style scoped>
.dashboard-shell {
  min-height: 100vh;
  background: #f8fafc;
}

.dashboard-sidebar {
  position: fixed;
  left: 0;
  top: 0;
  z-index: 40;
  width: 256px;
  height: 100vh;
  transform: translateX(-100%);
  border-right: 1px solid #e5e7eb;
  background: #fff;
  transition: transform 0.2s ease-in-out;
}

.dashboard-sidebar.mobile-open {
  transform: translateX(0);
}

.sidebar-inner {
  display: flex;
  height: 100%;
  flex-direction: column;
}

.sidebar-logo {
  display: flex;
  height: 64px;
  align-items: center;
  gap: 12px;
  border-bottom: 1px solid #eef2f7;
  padding: 0 24px;
  cursor: pointer;
}

.logo-icon {
  display: flex;
  width: 36px;
  height: 36px;
  align-items: center;
  justify-content: center;
  border-radius: 12px;
  background: rgba(59, 130, 246, 0.1);
}

.logo-text {
  font-size: 18px;
  font-weight: 600;
  color: #0f172a;
}

.sidebar-nav {
  flex: 1;
  padding: 16px 12px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.nav-item {
  width: 100%;
  border: none;
  background: transparent;
  display: flex;
  align-items: center;
  gap: 12px;
  border-radius: 12px;
  padding: 12px 16px;
  color: rgba(15, 23, 42, 0.7);
  font-size: 14px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s;
}

.nav-item:hover {
  background: #f1f5f9;
  color: #0f172a;
}

.nav-item.active {
  background: #e2e8f0;
  color: #0f172a;
}

.nav-icon {
  font-size: 18px;
}

.sidebar-footer {
  border-top: 1px solid #eef2f7;
  padding: 16px;
  text-align: center;
  font-size: 12px;
  color: rgba(15, 23, 42, 0.5);
}

.dashboard-main-wrap {
  margin-left: 0;
}

.dashboard-topbar {
  position: sticky;
  top: 0;
  z-index: 20;
  height: 64px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 24px 0 64px;
  background: rgba(248, 250, 252, 0.85);
  backdrop-filter: blur(10px);
  border-bottom: 1px solid #e5e7eb;
}

.topbar-title {
  font-size: 16px;
  font-weight: 600;
  color: #0f172a;
}

.dashboard-main {
  padding: 20px;
}

.mobile-menu-btn {
  position: fixed;
  left: 16px;
  top: 14px;
  z-index: 50;
  width: 36px;
  height: 36px;
  border: none;
  border-radius: 10px;
  background: #fff;
  box-shadow: 0 1px 3px rgba(15, 23, 42, 0.12);
  cursor: pointer;
}

.mobile-mask {
  position: fixed;
  inset: 0;
  z-index: 30;
  background: rgba(15, 23, 42, 0.2);
  backdrop-filter: blur(2px);
}

.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}

.notification-badge {
  margin-right: 4px;
}

.ai-assistant-entry {
  position: fixed;
  right: 24px;
  bottom: 24px;
  z-index: 3000;
}

:deep(.ai-assistant-drawer .el-drawer__body) {
  padding: 0;
  overflow: hidden;
}

.login-layout {
  height: 100vh;
  overflow: hidden;
}

@media (min-width: 1024px) {
  .dashboard-sidebar {
    transform: translateX(0);
  }

  .mobile-menu-btn,
  .mobile-mask {
    display: none;
  }

  .dashboard-main-wrap {
    margin-left: 256px;
  }

  .dashboard-topbar {
    padding-left: 24px;
  }
}
</style>
