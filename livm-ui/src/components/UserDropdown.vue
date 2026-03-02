<template>
  <el-dropdown trigger="click">
    <div class="user-dropdown" @click.stop>
      <el-avatar :size="32">
        {{ displayName.charAt(0) || 'U' }}
      </el-avatar>
      <span class="username">{{ displayName }}</span>
      <el-icon><ArrowDown /></el-icon>
    </div>
    <template #dropdown>
      <el-dropdown-menu>
        <el-dropdown-item @click="goSessions">
          <el-icon><Monitor /></el-icon>
          登录设备
        </el-dropdown-item>
        <el-dropdown-item divided @click="onLogout">
          <el-icon><SwitchButton /></el-icon>
          退出登录
        </el-dropdown-item>
      </el-dropdown-menu>
    </template>
  </el-dropdown>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { ArrowDown, Monitor, SwitchButton } from '@element-plus/icons-vue'
import { useUserStore } from '@/stores/user'
import { logout as logoutApi } from '@/api/auth'

const router = useRouter()
const userStore = useUserStore()

const logoutLoading = ref(false)

const displayName = computed(() => {
  return userStore.userInfo?.nickname || userStore.userInfo?.username || '用户'
})

const goSessions = () => {
  router.push('/sessions')
}

const onLogout = async () => {
  try {
    await ElMessageBox.confirm(
      '退出后需要重新登录才能使用系统',
      '确认退出登录？',
      { type: 'warning', confirmButtonText: '确定退出', cancelButtonText: '取消' },
    )
  } catch (e) {
    // 用户取消
    return
  }

  logoutLoading.value = true
  try {
    await logoutApi()
    ElMessage.success('已退出登录')
  } catch (error) {
    // 即使接口失败，也继续登出流程
  } finally {
    logoutLoading.value = false
    userStore.logout()
    router.replace('/login')
  }
}
</script>

<style scoped>
.user-dropdown {
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  padding: 4px 8px;
  border-radius: 6px;
  transition: background-color 0.2s;
}

.user-dropdown:hover {
  background-color: rgba(0, 0, 0, 0.05);
}

.username {
  font-size: 14px;
  color: #303133;
  max-width: 100px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
</style>

