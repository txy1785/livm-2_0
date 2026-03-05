import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { fileURLToPath, URL } from 'node:url'

// https://vite.dev/config/
export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url)),
    },
  },
  server: {
    host: '0.0.0.0',
    proxy: {
      // 将前端的 /api 请求代理到后端（后端 context-path 也是 /api）
      '/api': {
        target: 'http://localhost:8089',
        changeOrigin: true,
      },
    },
  },
  build: {
    // Vite 默认已做 Tree Shaking 和压缩，这里主要做代码分割优化
    rollupOptions: {
      output: {
        manualChunks: {
          vue: ['vue', 'vue-router', 'pinia'],
          element: ['element-plus'],
          echarts: ['echarts'],
        },
      },
    },
    chunkSizeWarningLimit: 1000,
  },
})
