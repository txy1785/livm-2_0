import type { RouteRecordRaw } from 'vue-router'

export const financeRoutes: RouteRecordRaw[] = [
  {
    path: '/finance',
    component: () => import('@/views/finance/FinanceHome.vue'),
    meta: { title: '财务管家', module: 'finance' },
    redirect: '/finance/overview', // 默认重定向到概览页面
    children: [
      {
        path: 'overview',
        name: 'FinanceOverview',
        component: () => import('@/views/finance/FinanceOverview.vue'),
        meta: { title: '财务概览', module: 'finance' },
      },
      {
        path: 'accounts',
        name: 'FinanceAccount',
        component: () => import('@/views/finance/FinanceAccount.vue'),
        meta: { title: '账户管理', module: 'finance' },
      },
      {
        path: 'records',
        name: 'FinanceRecord',
        component: () => import('@/views/finance/FinanceRecord.vue'),
        meta: { title: '收支记录', module: 'finance' },
      },
      {
        path: 'budgets',
        name: 'FinanceBudget',
        component: () => import('@/views/finance/FinanceBudget.vue'),
        meta: { title: '预算管理', module: 'finance' },
      },
      {
        path: 'reports',
        name: 'FinanceReport',
        component: () => import('@/views/finance/FinanceReport.vue'),
        meta: { title: '报表分析', module: 'finance' },
      },
    ],
  },
]

