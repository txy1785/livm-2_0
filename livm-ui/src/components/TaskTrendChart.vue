<!-- 本周任务完成趋势折线图组件 -->
<template>
    <el-card shadow="never">
      <template #header>
        <span>本周任务完成趋势</span>
      </template>
      <div ref="chartRef" style="width: 100%; height: 300px;"></div>
    </el-card>
  </template>
  
  <script setup lang="ts">
  import { ref, onMounted, onUnmounted } from 'vue'
  import * as echarts from 'echarts'
  
  const chartRef = ref<HTMLDivElement>()
  let chartInstance: echarts.ECharts | null = null
  
  onMounted(() => {
    if (!chartRef.value) return
    
    chartInstance = echarts.init(chartRef.value)
    
    // 示例数据（实际应从后端获取）
    const option = {
      xAxis: {
        type: 'category',
        data: ['周一', '周二', '周三', '周四', '周五', '周六', '周日']
      },
      yAxis: {
        type: 'value'
      },
      series: [
        {
          data: [2, 5, 3, 7, 4, 6, 3],
          type: 'line',
          smooth: true
        }
      ]
    }
    
    chartInstance.setOption(option)
    
    // 响应式调整
    window.addEventListener('resize', handleResize)
  })
  
  onUnmounted(() => {
    window.removeEventListener('resize', handleResize)
    chartInstance?.dispose()
  })
  
  function handleResize() {
    chartInstance?.resize()
  }
  </script>