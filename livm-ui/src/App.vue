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
        <el-menu-item index="/dashboard">仪表盘</el-menu-item>
        <el-menu-item index="/home">首页</el-menu-item>
        <el-menu-item index="/kb">知识库</el-menu-item>
        <el-menu-item index="/tasks">任务列表</el-menu-item>
        <el-menu-item index="/tasks/today">今日任务</el-menu-item>
        <el-sub-menu index="/finance">
          <template #title>财务管家</template>
          <el-menu-item index="/finance/accounts">账户管理</el-menu-item>
          <el-menu-item index="/finance/records">收支记录</el-menu-item>
          <el-menu-item index="/finance/budgets">预算管理</el-menu-item>
          <el-menu-item index="/finance/reports">报表分析</el-menu-item>
        </el-sub-menu>
      </el-menu>
    </el-header>
    <el-main class="app-main">
      <router-view />
    </el-main>
  </el-container>
</template>

<script setup lang="ts">
import { useRoute, useRouter } from 'vue-router'

const route = useRoute()
const router = useRouter()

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
