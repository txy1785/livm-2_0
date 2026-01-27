<template>
  <div class="home">
    <h1>欢迎使用 Life Manager</h1>
    <p>请选择要进入的功能模块。</p>
    <div class="home-actions">
      <el-button type="primary" @click="$router.push('/kb')">进入知识库</el-button>
      <el-button @click="$router.push('/tasks/today')" style="margin-left: 12px;">
        今日任务
      </el-button>
      <el-button @click="$router.push('/finance/accounts')" style="margin-left: 12px;">
        财务管家
      </el-button>
    </div>
  </div>
</template>

<script setup lang="ts">
</script>

<style scoped>
.home {
  padding: 40px;
}

.home-actions {
  margin-top: 16px;
}
</style>

