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
    </el-main>
  </el-container>
</template>

<script setup lang="ts">
import { useRoute, useRouter } from 'vue-router'
import { Calendar, DataLine, House, List, Notebook, Wallet, TrendCharts, Folder } from '@element-plus/icons-vue'
import GlobalLoading from '@/components/GlobalLoading.vue'
import GlobalErrorHandler from '@/components/GlobalErrorHandler.vue'

const route = useRoute()
const router = useRouter()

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
</style>
