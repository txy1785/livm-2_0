import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import { financeRoutes } from './modules/finance'
import { healthRoutes } from './modules/health'
import { useUserStore } from '@/stores/user'

const baseRoutes: RouteRecordRaw[] = [
  // 默认进"生活首页"，未登录会被守卫拦回 /login
  { path: '/', redirect: '/home' },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/Login.vue'),
    meta: { title: '登录', public: true },
  },
  {
    path: '/home',
    name: 'Home',
    component: () => import('@/views/Home.vue'),
    meta: { title: '生活首页' },
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: () => import('@/views/dashboard/Dashboard.vue'),
    meta: { title: '生活看板' },
  },
  {
    path: '/habits',
    name: 'HabitCheckin',
    component: () => import('@/views/habit/HabitCheckin.vue'),
    meta: { title: '习惯打卡' },
  },
  {
    path: '/kb',
    name: 'KnowledgeBase',
    component: () => import('@/views/kb/KnowledgeBase.vue'),
    meta: { title: '知识库' },
  },
  {
    path: '/tasks/today',
    name: 'TodayTasks',
    component: () => import('@/views/task/TodayTasks.vue'),
    meta: { title: '今日任务' },
  },
  {
    path: '/tasks',
    name: 'TaskList',
    component: () => import('@/views/task/TaskList.vue'),
    meta: { title: '任务列表' },
  },
  {
    path: '/schedules',
    name: 'ScheduleList',
    component: () => import('@/views/schedule/ScheduleList.vue'),
    meta: { title: '日程管理' },
  },
  {
    path: '/assets',
    name: 'AssetLibrary',
    component: () => import('@/views/asset/AssetLibrary.vue'),
    meta: { title: '个人资产库' },
  },
  {
    path: '/notifications',
    name: 'NotificationCenter',
    component: () => import('@/views/NotificationCenter.vue'),
    meta: { title: '通知中心' },
  },
  {
    path: '/operation-logs',
    name: 'OperationLog',
    component: () => import('@/views/OperationLog.vue'),
    meta: { title: '操作日志' },
  },
  {
    path: '/sessions',
    name: 'SessionManagement',
    component: () => import('@/views/SessionManagement.vue'),
    meta: { title: '登录设备管理' },
  },
]

const routes: RouteRecordRaw[] = [...baseRoutes, ...financeRoutes, ...healthRoutes]

const router = createRouter({ history: createWebHistory(), routes })

// 简单路由守卫：未登录时拦截需要认证的页面
router.beforeEach((to, _from, next) => {
  // 设置浏览器标题（增强“产品感”）
  if (typeof to.meta.title === 'string') {
    document.title = `Life Manager · ${to.meta.title}`
  }
  const userStore = useUserStore()
  const token = userStore.token
  if (to.meta.public) {
    return next()
  }
  if (!token && to.path !== '/login') {
    return next({ path: '/login', query: { redirect: to.fullPath } })
  }
  next()
})

export default router