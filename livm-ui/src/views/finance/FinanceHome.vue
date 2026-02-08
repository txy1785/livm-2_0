<template>
  <div class="finance-home-page">
    <!-- 显示子路由组件 -->
    <router-view />
  </div>
</template>

<script setup lang="ts">
// FinanceHome 作为布局容器，只负责显示子路由
</script>

<style scoped>
.finance-home-page {
  padding: 20px;
}
</style>

