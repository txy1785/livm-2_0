import { createRouter, createWebHistory } from 'vue-router'
import Login from '@/views/Login.vue'
import Home from '@/views/Home.vue'
import TodayTasks from '@/views/task/TodayTasks.vue'
import TaskList from '@/views/task/TaskList.vue'
import Dashboard from '@/views/dashboard/Dashboard.vue'
import ScheduleList from '@/views/schedule/ScheduleList.vue'
import FinanceAccount from '@/views/finance/FinanceAccount.vue'
import FinanceRecord from '@/views/finance/FinanceRecord.vue'
import FinanceBudget from '@/views/finance/FinanceBudget.vue'
import FinanceReport from '@/views/finance/FinanceReport.vue'
// 健康追踪模块页面使用路由懒加载
const HealthHome = () => import('@/views/health/HealthHome.vue')
const HealthSleep = () => import('@/views/health/HealthSleep.vue')
const HealthExercise = () => import('@/views/health/HealthExercise.vue')
const HealthReport = () => import('@/views/health/HealthReport.vue')

const routes = [
  // 默认进“生活首页”，未登录会被守卫拦回 /login
  { path: '/', redirect: '/home' },
  {
    path: '/login',
    name: 'Login',
    component: Login,
    meta: { title: '登录', public: true },
  },
  {
    path: '/home',
    name: 'Home',
    component: Home,
    meta: { title: '生活首页' },
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: Dashboard,
    meta: { title: '生活看板' },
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
    component: TodayTasks,
    meta: { title: '今日任务' },
  },
  {
    path: '/tasks',
    name: 'TaskList',
    component: TaskList,
    meta: { title: '任务列表' },
  },
  {
    path: '/schedules',
    name: 'ScheduleList',
    component: ScheduleList,
    meta: { title: '日程列表' },
  },

   // 财务管家模块路由
  {
    path: '/finance/accounts',
    name: 'FinanceAccount',
    component: FinanceAccount,
    meta: { title: '账户管理' },
  },
  {
    path: '/finance/records',
    name: 'FinanceRecord',
    component: FinanceRecord,
    meta: { title: '收支记录' },
  },
  {
    path: '/finance/budgets',
    name: 'FinanceBudget',
    component: FinanceBudget,
    meta: { title: '预算管理' },
  },
  {
    path: '/finance/reports',
    name: 'FinanceReport',
    component: FinanceReport,
    meta: { title: '报表分析' },
  },

  // 健康追踪模块统一入口
  {
    path: '/health',
    name: 'HealthHome',
    component: HealthHome,
    meta: { title: '健康追踪' },
  },

  // 健康追踪模块路由
  {
    path: '/health/sleep',
    name: 'HealthSleep',
    component: HealthSleep,
    meta: { title: '作息记录' },
  },
  {
    path: '/health/exercise',
    name: 'HealthExercise',
    component: HealthExercise,
    meta: { title: '运动记录' },
  },
  {
    path: '/health/report',
    name: 'HealthReport',
    component: HealthReport,
    meta: { title: '健康报告' },
  },
]

const router = createRouter({ history: createWebHistory(), routes })

// 简单路由守卫：未登录时拦截需要认证的页面
router.beforeEach((to, _from, next) => {
  // 设置浏览器标题（增强“产品感”）
  if (typeof to.meta.title === 'string') {
    document.title = `Life Manager · ${to.meta.title}`
  }
  const token = localStorage.getItem('token')
  if (to.meta.public) {
    return next()
  }
  if (!token && to.path !== '/login') {
    return next({ path: '/login' })
  }
  next()
})

export default router