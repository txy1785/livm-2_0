<template>
  <!-- 这个组件不渲染可视内容，只负责监听全局错误并提示 -->
  <div style="display: none" />
</template>

<script setup lang="ts">
import { onMounted, onUnmounted } from 'vue'
import { ElMessage } from 'element-plus'

function handleError(event: ErrorEvent) {
  if (!event.message) return
  
  // 忽略 ResizeObserver 相关警告（这是浏览器的一个已知问题，不影响功能）
  const resizeObserverLoopErrRe = /^[^(]*ResizeObserver loop/
  if (resizeObserverLoopErrRe.test(event.message)) {
    return
  }
  
  ElMessage.error(event.message || '发生未知错误，请稍后重试')
}

function handleUnhandledRejection(event: PromiseRejectionEvent) {
  const reason = event.reason
  const message =
    (reason && (reason.message || reason.msg || reason.toString?.())) ||
    '请求失败，请稍后重试'
  ElMessage.error(message)
}

onMounted(() => {
  window.addEventListener('error', handleError)
  window.addEventListener('unhandledrejection', handleUnhandledRejection)
})

onUnmounted(() => {
  window.removeEventListener('error', handleError)
  window.removeEventListener('unhandledrejection', handleUnhandledRejection)
})
</script>

