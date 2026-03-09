<template>
  <div class="health-home-page">
    <el-card shadow="never" class="intro-card">
      <div class="intro-header">
        <h2>健康追踪中心</h2>
        <p class="intro-subtitle">
          这里集中管理你的作息、运动和整体健康数据，帮助你形成稳定的生活节律。
        </p>
      </div>
    </el-card>

    <el-row :gutter="20" class="entry-row">
      <el-col :xs="24" :sm="12" :md="8">
        <el-card shadow="hover" class="entry-card" @click="go('/health/sleep')">
          <div class="entry-icon sleep">
            <el-icon><Moon /></el-icon>
          </div>
          <div class="entry-title">作息记录</div>
          <div class="entry-desc">记录每日入睡与起床时间，观察睡眠时长与质量的变化。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="8">
        <el-card shadow="hover" class="entry-card" @click="go('/health/exercise')">
          <div class="entry-icon exercise">
            <el-icon><Bicycle /></el-icon>
          </div>
          <div class="entry-title">运动记录</div>
          <div class="entry-desc">管理各种运动类型、时长与卡路里，让训练更有章法。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="8">
        <el-card shadow="hover" class="entry-card" @click="go('/health/weight')">
          <div class="entry-icon weight">
            <el-icon><DataLine /></el-icon>
          </div>
          <div class="entry-title">体重记录</div>
          <div class="entry-desc">记录每日体重变化，查看体重趋势图，设置体重目标并追踪进度。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="8">
        <el-card shadow="hover" class="entry-card" @click="go('/health/report')">
          <div class="entry-icon report">
            <el-icon><TrendCharts /></el-icon>
          </div>
          <div class="entry-title">健康报告</div>
          <div class="entry-desc">按时间范围查看睡眠、运动和体重的趋势和分布，一次性把握整体状态。</div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { useRouter } from 'vue-router'
import { Moon, Bicycle, TrendCharts, DataLine } from '@element-plus/icons-vue'

const router = useRouter()

function go(path: string) {
  router.push(path)
}
</script>

<style scoped>
.health-home-page { padding: 4px; }
.health-home-page :deep(.el-card){ border-radius:14px; border:1px solid #e5e7eb; }

.intro-card {
  margin-bottom: 20px;
}

.intro-header h2 {
  margin: 0 0 8px;
  font-size: 22px;
  color: #0f172a;
}

.intro-subtitle {
  margin: 0;
  font-size: 14px;
  color: #64748b;
}

.entry-row {
  margin-top: 4px;
}

.entry-card {
  cursor: pointer;
  border-radius: 14px;
  border: none;
  padding: 16px 18px;
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.entry-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.06);
}

.entry-icon {
  width: 40px;
  height: 40px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  margin-bottom: 10px;
  font-size: 20px;
}

.entry-icon.sleep {
  background: linear-gradient(135deg, #667eea, #764ba2);
}

.entry-icon.exercise {
  background: linear-gradient(135deg, #67c23a, #85ce61);
}

.entry-icon.report {
  background: linear-gradient(135deg, #409eff, #79bbff);
}

.entry-title {
  font-size: 16px;
  font-weight: 600;
  margin-bottom: 4px;
  color: #0f172a;
}

.entry-desc {
  font-size: 13px;
  color: #64748b;
  line-height: 1.6;
}
</style>

