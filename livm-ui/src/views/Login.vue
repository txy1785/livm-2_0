<template>
  <div class="login-page">
    <div class="login-shell">
      <div class="brand-section">
        <div class="brand-icon" aria-hidden="true">☼</div>
        <h1 class="brand-title">生活管理</h1>
        <p class="brand-subtitle">让每一天都井井有条</p>
      </div>

      <el-card class="login-card" shadow="never">
        <div class="card-header">
          <h2 class="card-title">欢迎回来</h2>
          <p class="card-description">请输入您的邮箱和密码登录账户</p>
        </div>

        <el-form ref="formRef" :model="form" :rules="rules" label-width="0" @submit.prevent="handleLogin">
          <div class="form-grid">
            <el-form-item prop="username" class="form-item">
              <div class="field-head">
                <label class="field-label">邮箱</label>
              </div>
              <el-input
                v-model="form.username"
                autocomplete="username"
                placeholder="your@email.com"
                size="large"
                class="form-input"
                @keyup.enter="handleLogin"
              />
            </el-form-item>

            <el-form-item prop="password" class="form-item">
              <div class="field-head between">
                <label class="field-label">密码</label>
                <a class="muted-link" href="javascript:void(0)">忘记密码？</a>
              </div>
              <el-input
                v-model="form.password"
                type="password"
                show-password
                autocomplete="current-password"
                placeholder="请输入密码"
                size="large"
                class="form-input"
                @keyup.enter="handleLogin"
              />
            </el-form-item>

            <div v-if="loginError" class="error-tip">{{ loginError }}</div>

            <el-form-item class="form-item submit-item">
              <el-button type="primary" :loading="loading" class="login-button" @click="handleLogin">
                <template v-if="loading">登录中...</template>
                <template v-else>登录</template>
              </el-button>
            </el-form-item>
          </div>
        </el-form>

        <div class="register-tip">
          还没有账户？
          <a class="register-link" href="javascript:void(0)">立即注册</a>
        </div>
      </el-card>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, FormInstance, FormRules } from 'element-plus'
import request from '@/utils/request'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const formRef = ref<FormInstance>()
const loading = ref(false)
const loginError = ref('')

const form = reactive({
  username: '',
  password: '',
})

const rules: FormRules = {
  username: [
    { required: true, message: '请输入邮箱或用户名', trigger: 'blur' },
    { min: 2, message: '长度至少 2 个字符', trigger: 'blur' },
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码长度至少 6 位', trigger: 'blur' },
  ],
}

onMounted(() => {
  setTimeout(() => {
    const usernameInput = document.querySelector('.login-card input[autocomplete="username"]') as HTMLInputElement
    usernameInput?.focus()
  }, 80)
})

const handleLogin = () => {
  if (!formRef.value) return
  loginError.value = ''

  formRef.value.validate(async (valid) => {
    if (!valid) return
    loading.value = true

    try {
      const res = await request.post('/api/auth/login', {
        username: form.username.trim(),
        password: form.password,
      })
      const token = res.token
      localStorage.setItem('token', token)

      if (userStore.setToken) {
        userStore.setToken(token)
      }

      ElMessage.success({ message: '登录成功，欢迎回来！', duration: 1800 })

      const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : ''
      router.push(redirect || '/home')
    } catch (error: any) {
      loginError.value = error?.message || '登录失败，请检查账号或密码'
      form.password = ''
    } finally {
      loading.value = false
    }
  })
}
</script>

<style scoped>
.login-page {
  height: 100vh;
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background: #f5f2ed;
  overflow: hidden;
}

.login-shell {
  width: 100%;
  max-width: 460px;
  display: flex;
  flex-direction: column;
  gap: 28px;
}

.brand-section {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
}

.brand-icon {
  width: 56px;
  height: 56px;
  border-radius: 16px;
  background: #f2e7d8;
  color: #d97706;
  display: grid;
  place-items: center;
  font-size: 22px;
  line-height: 1;
}

.brand-title {
  margin: 0;
  color: #111827;
  font-size: 38px;
  font-weight: 700;
}

.brand-subtitle {
  margin: 0;
  color: #6b7280;
  font-size: 22px;
}

.login-card {
  border-radius: 20px;
  border: 1px solid #ece7df;
  box-shadow: 0 8px 24px rgba(15, 23, 42, 0.08);
}

.card-header {
  text-align: center;
  margin-bottom: 20px;
}

.card-title {
  margin: 2px 0 8px;
  font-size: 34px;
  font-weight: 700;
  color: #0f172a;
}

.card-description {
  margin: 0;
  color: #6b7280;
  font-size: 21px;
}

.form-grid {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.form-item {
  margin-bottom: 14px;
}

.field-head {
  display: flex;
  align-items: center;
  width: 100%;
  margin-bottom: 8px;
}

.field-head.between {
  justify-content: space-between;
}

.field-head.between .field-label {
  flex-shrink: 0;
}

.field-head.between .muted-link {
  margin-left: auto;
  text-align: right;
}

.field-label {
  font-size: 20px;
  color: #0f172a;
  font-weight: 500;
}

.muted-link {
  font-size: 18px;
  color: #64748b;
  text-decoration: none;
}

.muted-link:hover {
  color: #334155;
}

.login-card :deep(.el-input__wrapper) {
  min-height: 52px;
  border-radius: 14px;
  box-shadow: 0 0 0 1px #e5e7eb inset;
  background: #fff;
}

.login-card :deep(.el-input.is-focus .el-input__wrapper) {
  box-shadow: 0 0 0 2px rgba(217, 119, 6, 0.25);
}

.error-tip {
  border-radius: 10px;
  background: rgba(239, 68, 68, 0.1);
  color: #dc2626;
  font-size: 15px;
  padding: 10px 12px;
  margin-bottom: 10px;
}

.submit-item {
  margin-top: 2px;
}

.login-button {
  width: 100%;
  height: 52px;
  border-radius: 14px;
  font-size: 20px;
  font-weight: 600;
  border: none;
  background: #d97706;
}

.login-button:hover,
.login-button:focus {
  background: #c86f06;
}

.register-tip {
  margin-top: 8px;
  text-align: center;
  font-size: 18px;
  color: #64748b;
}

.register-link {
  color: #d97706;
  text-decoration: none;
  font-weight: 500;
}

.register-link:hover {
  text-decoration: underline;
}

@media (max-width: 640px) {
  .login-shell {
    max-width: 100%;
    gap: 20px;
  }

  .brand-title {
    font-size: 30px;
  }

  .brand-subtitle {
    font-size: 18px;
  }

  .card-title {
    font-size: 30px;
  }

  .card-description,
  .field-label,
  .register-tip,
  .muted-link,
  .login-button {
    font-size: 17px;
  }
}
</style>
