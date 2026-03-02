<template>
  <div class="session-management-page">
    <el-card shadow="never">
      <template #header>
        <div class="page-header">
          <h2>登录设备管理</h2>
        </div>
      </template>

      <el-table v-loading="loading" :data="sessions" style="width: 100%">
        <el-table-column prop="deviceType" label="设备类型" width="120">
          <template #default="{ row }">
            <el-tag :type="getDeviceTagType(row.deviceType)">
              {{ row.deviceType }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="browser" label="浏览器" width="120" />
        <el-table-column prop="os" label="操作系统" width="120" />
        <el-table-column prop="ip" label="IP 地址" width="140" />
        <el-table-column prop="location" label="位置" width="120" />
        <el-table-column prop="loginTime" label="登录时间" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.loginTime) }}
          </template>
        </el-table-column>
        <el-table-column prop="lastAccessTime" label="最后活动" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.lastAccessTime) }}
          </template>
        </el-table-column>
        <el-table-column label="当前设备" width="100">
          <template #default="{ row }">
            <el-tag v-if="row.isCurrent" type="success">当前</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100">
          <template #default="{ row }">
            <el-button
              v-if="!row.isCurrent"
              type="danger"
              link
              size="small"
              @click="kickout(row)"
            >
              踢出
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getSessions, kickoutSession } from '@/api/auth'

interface Session {
  sessionId: string
  deviceType: string
  browser: string
  os: string
  ip: string
  location: string
  loginTime: number
  lastAccessTime: number
  isCurrent: boolean
}

const loading = ref(false)
const sessions = ref<Session[]>([])

onMounted(() => {
  load()
})

async function load() {
  loading.value = true
  try {
    const data = await getSessions()
    sessions.value = data || []
  } catch (e: any) {
    ElMessage.error(e.message || '加载会话列表失败')
  } finally {
    loading.value = false
  }
}

async function kickout(session: Session) {
  try {
    await ElMessageBox.confirm(
      `确定要踢出该设备吗？设备信息：${session.deviceType} - ${session.browser}`,
      '确认踢出',
      { type: 'warning' },
    )
    await kickoutSession(session.sessionId)
    ElMessage.success('已踢出该设备')
    load()
  } catch (e: any) {
    if (e !== 'cancel') {
      ElMessage.error(e.message || '踢出失败')
    }
  }
}

function getDeviceTagType(deviceType: string) {
  switch (deviceType) {
    case 'PC':
      return 'primary'
    case 'Mobile':
      return 'success'
    case 'Tablet':
      return 'warning'
    default:
      return 'info'
  }
}

function formatDateTime(timestamp: number) {
  if (!timestamp) return '-'
  const date = new Date(timestamp)
  return date.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  })
}
</script>

<style scoped>
.session-management-page {
  padding: 20px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.page-header h2 {
  margin: 0;
  font-size: 20px;
  color: #303133;
}
</style>

