<template>
  <transition name="fade">
    <div v-if="appStore.globalLoading" class="global-loading">
      <div class="spinner" />
      <div class="text">加载中，请稍候...</div>
    </div>
  </transition>
</template>

<script setup lang="ts">
import { useAppStore } from '@/stores/app'

const appStore = useAppStore()
</script>

<style scoped>
.global-loading {
  position: fixed;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.6);
  backdrop-filter: blur(4px);
  z-index: 9999;
}

.spinner {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  border: 4px solid rgba(64, 158, 255, 0.3);
  border-top-color: #409eff;
  animation: spin 0.8s linear infinite;
  margin-bottom: 8px;
}

.text {
  font-size: 14px;
  color: #606266;
}

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>

