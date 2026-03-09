<template>
  <div class="finance-overview-page">
    <el-card shadow="never" class="intro-card">
      <div class="intro-header">
        <h2>财务管家中心</h2>
        <p class="intro-subtitle">
          从账户到收支、预算与报表，一处集中管理你的个人财务。
        </p>
      </div>
    </el-card>

    <el-row :gutter="20" class="entry-row">
      <el-col :xs="24" :sm="12" :md="6">
        <el-card shadow="hover" class="entry-card" @click="go('/finance/accounts')">
          <div class="entry-icon accounts">
            <el-icon><Wallet /></el-icon>
          </div>
          <div class="entry-title">账户管理</div>
          <div class="entry-desc">统一管理银行卡、支付账户和现金账户的余额。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="6">
        <el-card shadow="hover" class="entry-card" @click="go('/finance/records')">
          <div class="entry-icon records">
            <el-icon><List /></el-icon>
          </div>
          <div class="entry-title">收支记录</div>
          <div class="entry-desc">按分类记录每一笔收支，让钱的去向更清楚。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="6">
        <el-card shadow="hover" class="entry-card" @click="go('/finance/budgets')">
          <div class="entry-icon budgets">
            <el-icon><Tickets /></el-icon>
          </div>
          <div class="entry-title">预算管理</div>
          <div class="entry-desc">为重要支出设定预算，避免超支，提前预警。</div>
        </el-card>
      </el-col>

      <el-col :xs="24" :sm="12" :md="6">
        <el-card shadow="hover" class="entry-card" @click="go('/finance/reports')">
          <div class="entry-icon reports">
            <el-icon><TrendCharts /></el-icon>
          </div>
          <div class="entry-title">报表分析</div>
          <div class="entry-desc">通过图表查看各类支出的占比和趋势，做出更好的决策。</div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { useRouter } from 'vue-router'
import { Wallet, List, Tickets, TrendCharts } from '@element-plus/icons-vue'

const router = useRouter()

function go(path: string) {
  router.push(path)
}
</script>

<style scoped>
.finance-overview-page { padding: 4px; }
.intro-card {
  margin-bottom: 20px;
  border-radius: 14px;
  border: 1px solid #e5e7eb;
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

.entry-icon.accounts {
  background: linear-gradient(135deg, #409eff, #79bbff);
}

.entry-icon.records {
  background: linear-gradient(135deg, #67c23a, #85ce61);
}

.entry-icon.budgets {
  background: linear-gradient(135deg, #e6a23c, #f3d19e);
}

.entry-icon.reports {
  background: linear-gradient(135deg, #f56c6c, #f89898);
}

.entry-title {
  font-size: 16px;
  font-weight: 600;
  margin-bottom: 4px;
  color: #303133;
}

.entry-desc {
  font-size: 13px;
  color: #909399;
  line-height: 1.6;
}
</style>
