<template>
  <div class="login-page">
    <div class="login-container">
      <!-- 品牌区域 -->
      <div class="brand-section">
        <div class="logo-wrapper">
          <div class="logo-icon">LM</div>
        </div>
        <h1 class="brand-title">Life Manager</h1>
        <p class="brand-slogan">让生活管理更简单、更高效</p>
      </div>

      <!-- 登录表单 -->
      <el-card class="login-card" shadow="hover">
        <template #header>
          <div class="card-header">
            <h2 class="card-title">欢迎回来</h2>
            <p class="card-subtitle">请输入您的账号信息登录系统</p>
          </div>
        </template>

        <el-form
          :model="form"
          :rules="rules"
          ref="formRef"
          label-width="0"
          @submit.prevent="handleLogin"
        >
          <el-form-item prop="username">
            <el-input
              v-model="form.username"
              placeholder="请输入用户名"
              autocomplete="username"
              size="large"
              :prefix-icon="User"
              clearable
              @keyup.enter="handleLogin"
            >
              <template #prepend>
                <span class="input-label">用户名</span>
              </template>
            </el-input>
            <div v-if="form.username && !usernameValid" class="input-tip">
              <el-icon><Warning /></el-icon>
              <span>用户名不能为空</span>
            </div>
          </el-form-item>

          <el-form-item prop="password">
            <el-input
              v-model="form.password"
              type="password"
              placeholder="请输入密码"
              show-password
              autocomplete="current-password"
              size="large"
              :prefix-icon="Lock"
              clearable
              @keyup.enter="handleLogin"
            >
              <template #prepend>
                <span class="input-label">密码</span>
              </template>
            </el-input>
            <div v-if="form.password && passwordStrength > 0" class="password-strength">
              <span class="strength-label">密码强度：</span>
              <el-progress
                :percentage="passwordStrength"
                :color="getPasswordStrengthColor()"
                :stroke-width="4"
                :show-text="false"
              />
            </div>
          </el-form-item>

          <el-form-item>
            <div class="form-options">
              <el-checkbox v-model="rememberMe">记住我</el-checkbox>
              <el-link type="primary" underline="never" class="forgot-link">
                忘记密码？
              </el-link>
            </div>
          </el-form-item>

          <el-form-item>
            <el-button
              type="primary"
              :loading="loading"
              @click="handleLogin"
              size="large"
              class="login-button"
              :disabled="!canLogin"
            >
              <span v-if="!loading">立即登录</span>
              <span v-else>登录中...</span>
            </el-button>
          </el-form-item>
        </el-form>

        <!-- 登录提示 -->
        <div v-if="loginError" class="error-tip">
          <el-icon><WarningFilled /></el-icon>
          <span>{{ loginError }}</span>
        </div>
      </el-card>

      <!-- 底部提示 -->
      <div class="footer-tip">
        <p>首次使用？请联系管理员获取账号</p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref, computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, FormInstance, FormRules } from 'element-plus'
import { User, Lock, Warning, WarningFilled } from '@element-plus/icons-vue'
import request from '@/utils/request'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const formRef = ref<FormInstance>()
const loading = ref(false)
const rememberMe = ref(false)
const loginError = ref('')

const form = reactive({
  username: '',
  password: '',
})

// 用户名验证状态
const usernameValid = computed(() => {
  return form.username.trim().length > 0
})

// 密码强度计算
const passwordStrength = computed(() => {
  const pwd = form.password
  if (!pwd) return 0
  let strength = 0
  if (pwd.length >= 6) strength += 30
  if (pwd.length >= 8) strength += 20
  if (/[a-z]/.test(pwd) && /[A-Z]/.test(pwd)) strength += 20
  if (/\d/.test(pwd)) strength += 15
  if (/[^a-zA-Z\d]/.test(pwd)) strength += 15
  return Math.min(strength, 100)
})

// 获取密码强度颜色
const getPasswordStrengthColor = () => {
  const strength = passwordStrength.value
  if (strength < 50) return '#f56c6c'
  if (strength < 80) return '#e6a23c'
  return '#67c23a'
}

// 是否可以登录
const canLogin = computed(() => {
  return form.username.trim().length > 0 && form.password.length > 0 && !loading.value
})

const rules: FormRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 2, message: '用户名长度至少2个字符', trigger: 'blur' },
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码长度至少6个字符', trigger: 'blur' },
  ],
}

// 加载记住的用户名
onMounted(() => {
  const rememberedUsername = localStorage.getItem('remembered_username')
  if (rememberedUsername) {
    form.username = rememberedUsername
    rememberMe.value = true
  }
  // 自动聚焦用户名输入框
  setTimeout(() => {
    const usernameInput = document.querySelector('.login-card input[autocomplete="username"]') as HTMLInputElement
    if (usernameInput) {
      usernameInput.focus()
    }
  }, 100)
})

// 监听记住我选项
watch(rememberMe, (val) => {
  if (val && form.username) {
    localStorage.setItem('remembered_username', form.username)
  } else {
    localStorage.removeItem('remembered_username')
  }
})

const handleLogin = () => {
  if (!formRef.value) return
  loginError.value = ''
  formRef.value.validate(async (valid) => {
    if (!valid) {
      loginError.value = '请检查输入信息是否正确'
      return
    }
    loading.value = true
    try {
      // 后端登录接口：/api/auth/login
      const res = await request.post('/api/auth/login', {
        username: form.username.trim(),
        password: form.password,
      })
      // 响应拦截器已返回 res.data，这里 res 即为 LoginVO
      const token = res.token
      localStorage.setItem('token', token)
      
      // 更新用户状态
      if (userStore.setToken) {
        userStore.setToken(token)
      }
      
      // 处理记住我
      if (rememberMe.value) {
        localStorage.setItem('remembered_username', form.username.trim())
      } else {
        localStorage.removeItem('remembered_username')
      }
      
      // 显示成功提示
      ElMessage.success({
        message: '登录成功，欢迎回来！',
        duration: 2000,
      })
      
      // 延迟跳转，让用户看到成功提示
      setTimeout(() => {
        const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : ''
        router.push(redirect || '/home')
      }, 500)
    } catch (error: any) {
      loginError.value = error.message || '登录失败，请检查用户名和密码'
      // 清空密码
      form.password = ''
    } finally {
      loading.value = false
    }
  })
}
</script>

<style scoped>
.login-page {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px;
  position: relative;
  overflow: hidden;
}

.login-page::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg width="100" height="100" xmlns="http://www.w3.org/2000/svg"><defs><pattern id="grid" width="100" height="100" patternUnits="userSpaceOnUse"><path d="M 100 0 L 0 0 0 100" fill="none" stroke="rgba(255,255,255,0.05)" stroke-width="1"/></pattern></defs><rect width="100%" height="100%" fill="url(%23grid)"/></svg>');
  opacity: 0.3;
}

.login-container {
  position: relative;
  z-index: 1;
  width: 100%;
  max-width: 420px;
  animation: fadeInUp 0.6s ease-out;
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.brand-section {
  text-align: center;
  margin-bottom: 32px;
  color: white;
}

.logo-wrapper {
  margin-bottom: 16px;
}

.logo-icon {
  display: inline-block;
  width: 64px;
  height: 64px;
  line-height: 64px;
  background: rgba(255, 255, 255, 0.2);
  backdrop-filter: blur(10px);
  border-radius: 16px;
  font-size: 28px;
  font-weight: bold;
  color: white;
  border: 2px solid rgba(255, 255, 255, 0.3);
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.05);
  }
}

.brand-title {
  font-size: 32px;
  font-weight: 700;
  margin: 0 0 8px 0;
  text-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);
}

.brand-slogan {
  font-size: 14px;
  opacity: 0.9;
  margin: 0;
}

.login-card {
  background: rgba(255, 255, 255, 0.98);
  backdrop-filter: blur(10px);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.3);
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
}

.card-header {
  text-align: center;
  padding: 8px 0;
}

.card-title {
  font-size: 24px;
  font-weight: 600;
  color: #303133;
  margin: 0 0 8px 0;
}

.card-subtitle {
  font-size: 14px;
  color: #909399;
  margin: 0;
}

.login-card :deep(.el-form-item) {
  margin-bottom: 20px;
}

.login-card :deep(.el-input__wrapper) {
  border-radius: 8px;
  box-shadow: 0 0 0 1px #dcdfe6 inset;
  transition: all 0.3s;
}

.login-card :deep(.el-input__wrapper:hover) {
  box-shadow: 0 0 0 1px #c0c4cc inset;
}

.login-card :deep(.el-input.is-focus .el-input__wrapper) {
  box-shadow: 0 0 0 1px #409eff inset;
}

.input-label {
  font-size: 14px;
  color: #606266;
  min-width: 60px;
  display: inline-block;
}

.input-tip {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 12px;
  color: #f56c6c;
  margin-top: 4px;
}

.password-strength {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 8px;
}

.strength-label {
  font-size: 12px;
  color: #909399;
  min-width: 60px;
}

.form-options {
  display: flex;
  justify-content: space-between;
  align-items: center;
  width: 100%;
}

.forgot-link {
  font-size: 14px;
}

.login-button {
  width: 100%;
  height: 44px;
  font-size: 16px;
  font-weight: 500;
  border-radius: 8px;
  transition: all 0.3s;
}

.login-button:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.4);
}

.error-tip {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 12px;
  background: #fef0f0;
  border: 1px solid #fde2e2;
  border-radius: 8px;
  color: #f56c6c;
  font-size: 14px;
  margin-top: 16px;
  animation: shake 0.5s;
}

@keyframes shake {
  0%, 100% {
    transform: translateX(0);
  }
  25% {
    transform: translateX(-5px);
  }
  75% {
    transform: translateX(5px);
  }
}

.footer-tip {
  text-align: center;
  margin-top: 24px;
  color: rgba(255, 255, 255, 0.8);
  font-size: 13px;
}

/* 响应式设计 */
@media (max-width: 480px) {
  .login-container {
    max-width: 100%;
  }

  .brand-title {
    font-size: 24px;
  }

  .card-title {
    font-size: 20px;
  }
}
</style>

