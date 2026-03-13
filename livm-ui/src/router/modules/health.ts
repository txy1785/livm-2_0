import type { RouteRecordRaw } from 'vue-router'

// 健康记录，后续又需要就启用
// export const healthRoutes: RouteRecordRaw[] = [
//   {
//     path: '/health',
//     component: () => import('@/views/health/HealthLayout.vue'),
//     children: [
//       {
//         path: '',
//         name: 'HealthHome',
//         component: () => import('@/views/health/HealthHome.vue'),
//         meta: { title: '健康记录', module: 'health' },
//       },
//       {
//         path: 'sleep',
//         name: 'HealthSleep',
//         component: () => import('@/views/health/HealthSleep.vue'),
//         meta: { title: '作息记录', module: 'health' },
//       },
//       {
//         path: 'exercise',
//         name: 'HealthExercise',
//         component: () => import('@/views/health/HealthExercise.vue'),
//         meta: { title: '运动记录', module: 'health' },
//       },
//       {
//         path: 'weight',
//         name: 'HealthWeight',
//         component: () => import('@/views/health/HealthWeight.vue'),
//         meta: { title: '体重记录', module: 'health' },
//       },
//       {
//         path: 'report',
//         name: 'HealthReport',
//         component: () => import('@/views/health/HealthReport.vue'),
//         meta: { title: '健康报告', module: 'health' },
//       },
//     ],
//   },
// ]

export const healthRoutes: RouteRecordRaw[] = []

