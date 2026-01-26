import { createRouter, createWebHistory } from 'vue-router'
import Login from '@/views/Login.vue'
import Home from '@/views/Home.vue'
import TodayTasks from '@/views/task/TodayTasks.vue'
import TaskList from '@/views/task/TaskList.vue'
import Dashboard from '@/views/dashboard/Dashboard.vue'
import ScheduleList from '@/views/schedule/ScheduleList.vue'

const routes = [
  // 默认跳到登录页
  { path: '/', redirect: '/login' },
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
    meta: { title: '首页' },
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: Dashboard,
    meta: { title: '仪表盘' },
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
]

const router = createRouter({ history: createWebHistory(), routes })

// 简单路由守卫：未登录时拦截需要认证的页面
router.beforeEach((to, from, next) => {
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