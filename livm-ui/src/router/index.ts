import { createRouter, createWebHistory } from 'vue-router'
import Login from '@/views/Login.vue'
import Home from '@/views/Home.vue'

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
    path: '/kb',
    name: 'KnowledgeBase',
    component: () => import('@/views/kb/KnowledgeBase.vue'),
    meta: { title: '知识库' },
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