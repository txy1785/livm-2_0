<template>
  <transition name="fade">
    <div v-if="appStore.globalLoading" class="global-loading">
      <div class="loading-content">
        <div class="spinner" />
        <div class="text">{{ appStore.loadingMessage }}</div>
        <div class="loading-tip">请耐心等待，不要关闭页面</div>
      </div>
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
  background: rgba(255, 255, 255, 0.8);
  backdrop-filter: blur(4px);
  z-index: 9999;
}

.loading-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background: rgba(255, 255, 255, 0.95);
  border-radius: 8px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
}

.spinner {
  width: 48px;
  height: 48px;
  border-radius: 50%;
  border: 4px solid rgba(64, 158, 255, 0.2);
  border-top-color: #409eff;
  animation: spin 0.8s linear infinite;
  margin-bottom: 16px;
}

.text {
  font-size: 16px;
  font-weight: 500;
  color: #303133;
  margin-bottom: 8px;
}

.loading-tip {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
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

