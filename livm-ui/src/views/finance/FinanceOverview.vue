<template>
  <div class="finance-overview-page"></div>
</template>

<script setup lang="ts">
import { onMounted } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()

onMounted(() => {
  router.replace('/finance/records')
})
</script>

<style scoped>
.finance-overview-page {
  padding: 0;
}
</style>
