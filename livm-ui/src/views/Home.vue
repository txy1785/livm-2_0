<template>
  <div class="home">
    <h1>欢迎使用 Life Manager</h1>
    <p>点击下方按钮进入知识库模块。</p>
    <el-button type="primary" @click="$router.push('/kb')">进入知识库</el-button>
  </div>
</template>

<script setup lang="ts">
</script>

<style scoped>
.home {
  padding: 40px;
}
</style>

