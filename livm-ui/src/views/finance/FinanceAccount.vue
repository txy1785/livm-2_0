<template>
    <div class="finance-account-page">
      <div class="page-header">
        <div>
          <h2>账户管理</h2>
          <p>维护资金账户与余额</p>
        </div>
        <div class="page-actions">
          <el-button class="back-btn" @click="goTo('/finance/records')">返回记账理财</el-button>
          <el-button type="primary" @click="openCreateDialog">
            <el-icon><Plus /></el-icon>
            新建账户
          </el-button>
        </div>
      </div>

      <!-- 页面头部 -->
      <el-card shadow="never">
        <template #header>
          <div class="page-header-spacer"></div>
        </template>
  
        <!-- 账户列表表格 -->
        <el-table
          v-loading="loading"
          :data="sortedAccountList"
          border
          style="width: 100%"
        >
          <el-table-column prop="accountName" label="账户名称" min-width="150" />

          <el-table-column label="默认账户" width="140">
            <template #default="{ row }">
              <div class="default-cell">
                <el-switch
                  :model-value="row.isDefault === 1 ? 1 : 0"
                  :active-value="1"
                  :inactive-value="0"
                  size="small"
                  :loading="defaultSwitchLoadingId === row.id"
                  @change="(val: any) => handleToggleDefault(row, val)"
                />
                <el-tag v-if="row.isDefault === 1" size="small" type="success" class="default-tag">默认</el-tag>
              </div>
            </template>
          </el-table-column>
          
          <el-table-column prop="accountType" label="账户类型" width="120">
            <template #default="{ row }">
              <!-- 为什么使用 el-tag？
              - 美观：标签样式更美观
              - 区分：不同颜色区分不同类型
              - 易读：比纯文字更易读
              -->
              <el-tag :type="getAccountTypeTagType(row.accountType)" size="small">
                {{ getAccountTypeName(row.accountType) }}
              </el-tag>
            </template>
          </el-table-column>
          
          <el-table-column prop="balance" label="账户余额" width="150">
            <template #default="{ row }">
              <!-- 为什么格式化金额？
              - 显示：千分位分隔符，更易读
              - 精度：保留两位小数
              -->
              <span class="amount-text">{{ formatAmount(row.balance) }}</span>
            </template>
          </el-table-column>
          
          <el-table-column prop="remark" label="备注" min-width="200" show-overflow-tooltip />
          
          <el-table-column prop="createTime" label="创建时间" width="180">
            <template #default="{ row }">
              {{ formatDateTime(row.createTime) }}
            </template>
          </el-table-column>
          
          <el-table-column label="操作" width="220" fixed="right">
            <template #default="{ row }">
              <el-button type="success" link size="small" @click="openTransferDialog(row)">
                转账
              </el-button>
              <el-button type="primary" link size="small" @click="openEditDialog(row)">
                编辑
              </el-button>
              <el-button type="danger" link size="small" @click="handleDelete(row)">
                删除
              </el-button>
            </template>
          </el-table-column>
        </el-table>
      </el-card>
  
      <!-- 新建/编辑账户对话框 -->
      <el-dialog
        v-model="dialogVisible"
        :title="isEdit ? '编辑账户' : '新建账户'"
        width="500px"
      >
        <el-form
          :model="form"
          :rules="rules"
          ref="formRef"
          label-width="100px"
        >
          <el-form-item label="账户名称" prop="accountName">
            <!-- 为什么使用 el-input？
            - 样式统一：Element Plus 组件样式统一
            - 功能丰富：支持清空、字数限制等
            - 易于使用：API 简单
            -->
            <el-input
              v-model="form.accountName"
              placeholder="请输入账户名称"
              maxlength="50"
              show-word-limit
            />
          </el-form-item>
          
          <el-form-item label="账户类型" prop="accountType">
            <el-select
              v-model="form.accountType"
              placeholder="请选择账户类型"
              style="width: 100%"
            >
              <el-option label="银行卡" :value="1" />
              <el-option label="支付宝" :value="2" />
              <el-option label="微信" :value="3" />
              <el-option label="现金" :value="4" />
              <el-option label="其他" :value="5" />
            </el-select>
          </el-form-item>
          
          <el-form-item label="账户余额" prop="balance">
            <el-input-number
              v-model="form.balance"
              :precision="2"
              :step="0.01"
              :min="0"
              style="width: 100%"
              placeholder="请输入账户余额"
            />
          </el-form-item>
          
          <el-form-item label="备注">
            <el-input
              v-model="form.remark"
              type="textarea"
              :rows="3"
              placeholder="请输入备注（可选）"
              maxlength="200"
              show-word-limit
            />
          </el-form-item>
        </el-form>
        
        <template #footer>
          <el-button @click="dialogVisible = false">取 消</el-button>
          <el-button type="primary" :loading="dialogLoading" @click="handleSubmit">
            确 定
          </el-button>
        </template>
      </el-dialog>

      <!-- 转账对话框 -->
      <el-dialog
        v-model="transferDialogVisible"
        title="账户转账"
        width="500px"
      >
        <el-form
          :model="transferForm"
          :rules="transferRules"
          ref="transferFormRef"
          label-width="100px"
        >
          <el-form-item label="转出账户">
            <el-input
              :value="transferForm.fromAccountName"
              disabled
            />
          </el-form-item>
          
          <el-form-item label="转入账户" prop="toAccountId">
            <el-select
              v-model="transferForm.toAccountId"
              placeholder="请选择转入账户"
              style="width: 100%"
            >
              <el-option
                v-for="account in availableAccounts"
                :key="account.id"
                :label="account.accountName"
                :value="account.id"
              />
            </el-select>
          </el-form-item>
          
          <el-form-item label="转账金额" prop="amount">
            <el-input-number
              v-model="transferForm.amount"
              :precision="2"
              :step="0.01"
              :min="0.01"
              style="width: 100%"
              placeholder="请输入转账金额"
            />
          </el-form-item>
          
          <el-form-item label="转账日期" prop="transferDate">
            <el-date-picker
              v-model="transferForm.transferDate"
              type="date"
              placeholder="选择转账日期"
              format="YYYY-MM-DD"
              value-format="YYYY-MM-DD"
              style="width: 100%"
            />
          </el-form-item>
          
          <el-form-item label="备注">
            <el-input
              v-model="transferForm.remark"
              type="textarea"
              :rows="3"
              placeholder="请输入备注（可选）"
              maxlength="200"
              show-word-limit
            />
          </el-form-item>
        </el-form>
        
        <template #footer>
          <el-button @click="transferDialogVisible = false">取 消</el-button>
          <el-button type="primary" :loading="transferLoading" @click="handleTransfer">
            确 定
          </el-button>
        </template>
      </el-dialog>
    </div>
  </template>
  
  <script setup lang="ts">
  import { ref, reactive, computed, onMounted } from 'vue'
  import { useRouter } from 'vue-router'
  import { ElMessage, ElMessageBox, FormInstance, FormRules } from 'element-plus'
  import { Plus } from '@element-plus/icons-vue'
  import type { FinanceAccount, FinanceAccountDTO } from '@/api/finance/account'
  import {
    listAccounts,
    createAccount,
    updateAccount,
    deleteAccount,
    transferAccount,
  } from '@/api/finance/account'
  
  // ========== 响应式数据 ==========
  
  /**
   * 为什么使用 ref？
   * - ref 用于基本类型和对象引用
   * - 响应式：数据变化时自动更新视图
   */
  const loading = ref(false)
  const accountList = ref<FinanceAccount[]>([])
  const router = useRouter()
  const defaultSwitchLoadingId = ref<number | null>(null)
  const dialogVisible = ref(false)
  const dialogLoading = ref(false)
  const isEdit = ref(false)
  const formRef = ref<FormInstance>()

  function goTo(path: string) {
    router.push(path)
  }
  
  // 转账相关
  const transferDialogVisible = ref(false)
  const transferLoading = ref(false)
  const transferFormRef = ref<FormInstance>()
  const transferForm = reactive({
    fromAccountId: 0,
    fromAccountName: '',
    toAccountId: undefined as number | undefined,
    amount: 0,
    transferDate: new Date().toISOString().split('T')[0],
    remark: '',
  })
  
  const transferRules: FormRules = {
    toAccountId: [
      { required: true, message: '请选择转入账户', trigger: 'change' },
    ],
    amount: [
      { required: true, message: '请输入转账金额', trigger: 'blur' },
      { type: 'number', min: 0.01, message: '转账金额必须大于0', trigger: 'blur' },
    ],
    transferDate: [
      { required: true, message: '请选择转账日期', trigger: 'change' },
    ],
  }
  
  // 可选择的账户（排除当前转出账户）
  const availableAccounts = computed(() => {
    return accountList.value.filter((account) => account.id !== transferForm.fromAccountId)
  })

  // 默认账户置顶展示：isDefault=1 的排最前，其余保持 sort/createTime 的稳定排序
  const sortedAccountList = computed(() => {
    const list = Array.isArray(accountList.value) ? [...accountList.value] : []
    list.sort((a, b) => {
      const ad = a.isDefault === 1 ? 1 : 0
      const bd = b.isDefault === 1 ? 1 : 0
      if (ad !== bd) return bd - ad
      const as = typeof a.sort === 'number' ? a.sort : 0
      const bs = typeof b.sort === 'number' ? b.sort : 0
      if (as !== bs) return as - bs
      const at = a.createTime ? Date.parse(a.createTime) : 0
      const bt = b.createTime ? Date.parse(b.createTime) : 0
      return bt - at
    })
    return list
  })
  
  /**
   * 为什么使用 reactive？
   * - reactive 用于对象
   * - 自动深度响应式
   * - 适合表单数据
   */
  const form = reactive<FinanceAccountDTO>({
    accountName: '',
    accountType: 1,
    balance: 0,
    remark: '',
  })
  
  /**
   * 表单验证规则
   * 为什么需要验证？
   * - 用户体验：提前发现错误
   * - 数据质量：确保数据有效
   */
  const rules: FormRules = {
    accountName: [
      { required: true, message: '请输入账户名称', trigger: 'blur' },
      { max: 50, message: '账户名称长度不能超过50个字符', trigger: 'blur' },
    ],
    accountType: [
      { required: true, message: '请选择账户类型', trigger: 'change' },
    ],
    balance: [
      { required: true, message: '请输入账户余额', trigger: 'blur' },
      { type: 'number', min: 0, message: '账户余额不能小于0', trigger: 'blur' },
    ],
  }
  
  // ========== 方法 ==========
  
  /**
   * 加载账户列表
   * 
   * 为什么使用 async/await？
   * - 代码清晰：避免回调地狱
   * - 错误处理：try/catch 统一处理
   * - 易于理解：同步代码风格
   */
  async function loadAccounts() {
    loading.value = true
    try {
      const res = await listAccounts()
      // 为什么需要判断 res？
      // - API 可能返回 null 或 undefined
      // - 防止后续操作报错
      accountList.value = Array.isArray(res) ? res : []
    } catch (error: any) {
      ElMessage.error(error.message || '加载账户列表失败')
      accountList.value = []
    } finally {
      loading.value = false
    }
  }

  async function handleToggleDefault(row: FinanceAccount, val: 0 | 1) {
    if (!row || !row.id) return
    if (defaultSwitchLoadingId.value) return

    // 如果本来就是默认，且用户重复设置，直接返回
    if (val === 1 && row.isDefault === 1) return

    defaultSwitchLoadingId.value = row.id
    try {
      // 为了避免后端 updateById 过程中空字段覆盖风险，这里带上当前行的完整字段
      await updateAccount(row.id, {
        id: row.id,
        accountName: row.accountName,
        accountType: row.accountType,
        balance: row.balance,
        remark: row.remark || '',
        sort: row.sort,
        isDefault: val,
      })

      // 本地立即同步：设置默认时清空其他默认；取消默认只取消自己
      if (val === 1) {
        accountList.value = accountList.value.map((a) => ({
          ...a,
          isDefault: a.id === row.id ? 1 : 0,
        }))
      } else {
        accountList.value = accountList.value.map((a) => (a.id === row.id ? { ...a, isDefault: 0 } : a))
      }

      ElMessage.success(val === 1 ? '已设为默认账户' : '已取消默认账户')
    } catch (error: any) {
      // 失败时刷新一次，保证 UI 与后端一致
      await loadAccounts()
      ElMessage.error(error?.message || '设置默认账户失败')
    } finally {
      defaultSwitchLoadingId.value = null
    }
  }
  
  /**
   * 打开新建对话框
   * 
   * 为什么重置表单？
   * - 清除上次编辑的数据
   * - 确保表单是干净的
   */
  function openCreateDialog() {
    isEdit.value = false
    resetForm()
    dialogVisible.value = true
  }
  
  /**
   * 打开编辑对话框
   * 
   * 为什么需要复制数据？
   * - 避免直接修改原数据
   * - 取消编辑时不影响原数据
   */
  function openEditDialog(row: FinanceAccount) {
    isEdit.value = true
    form.id = row.id
    form.accountName = row.accountName
    form.accountType = row.accountType
    form.balance = row.balance
    form.remark = row.remark || ''
    dialogVisible.value = true
  }
  
  /**
   * 重置表单
   * 
   * 为什么需要重置？
   * - 新建和编辑共用同一个表单
   * - 切换时需要清空数据
   */
  function resetForm() {
    form.id = undefined
    form.accountName = ''
    form.accountType = 1
    form.balance = 0
    form.remark = ''
    // 为什么需要清除验证状态？
    // - 上次验证的错误提示需要清除
    formRef.value?.clearValidate()
  }
  
  /**
   * 提交表单
   * 
   * 为什么需要验证？
   * - 确保数据有效
   * - 提前发现错误
   */
  async function handleSubmit() {
    if (!formRef.value) return
    
    // 为什么使用 await？
    // - validate 是异步方法
    // - 需要等待验证完成
    await formRef.value.validate(async (valid) => {
      if (!valid) return
      
      dialogLoading.value = true
      try {
        if (isEdit.value && form.id) {
          // 更新账户
          await updateAccount(form.id, form)
          ElMessage.success('更新成功')
        } else {
          // 创建账户
          await createAccount(form)
          ElMessage.success('创建成功')
        }
        
        dialogVisible.value = false
        loadAccounts()  // 刷新列表
      } catch (error: any) {
        ElMessage.error(error.message || '保存失败')
      } finally {
        dialogLoading.value = false
      }
    })
  }
  
  /**
   * 打开转账对话框
   */
  function openTransferDialog(row: FinanceAccount) {
    transferForm.fromAccountId = row.id
    transferForm.fromAccountName = row.accountName
    transferForm.toAccountId = undefined
    transferForm.amount = 0
    transferForm.transferDate = new Date().toISOString().split('T')[0]
    transferForm.remark = ''
    transferFormRef.value?.clearValidate()
    transferDialogVisible.value = true
  }
  
  /**
   * 执行转账
   */
  async function handleTransfer() {
    if (!transferFormRef.value) return
    
    await transferFormRef.value.validate(async (valid) => {
      if (!valid) return
      
      // 检查余额是否充足
      const fromAccount = accountList.value.find((a) => a.id === transferForm.fromAccountId)
      if (fromAccount && fromAccount.balance < transferForm.amount) {
        ElMessage.error('转出账户余额不足')
        return
      }
      
      // 检查是否选择了不同的账户
      if (transferForm.fromAccountId === transferForm.toAccountId) {
        ElMessage.error('转出账户和转入账户不能相同')
        return
      }
      
      transferLoading.value = true
      try {
        await transferAccount({
          fromAccountId: transferForm.fromAccountId,
          toAccountId: transferForm.toAccountId!,
          amount: transferForm.amount,
          transferDate: transferForm.transferDate,
          remark: transferForm.remark,
        })
        ElMessage.success('转账成功')
        transferDialogVisible.value = false
        loadAccounts() // 刷新账户列表
      } catch (error: any) {
        ElMessage.error(error.message || '转账失败')
      } finally {
        transferLoading.value = false
      }
    })
  }

  /**
   * 删除账户
   * 
   * 为什么需要确认？
   * - 删除操作不可逆
   * - 防止误操作
   */
  async function handleDelete(row: FinanceAccount) {
    try {
      await ElMessageBox.confirm(
        `确定要删除账户「${row.accountName}」吗？`,
        '提示',
        {
          type: 'warning',
        }
      )
      
      await deleteAccount(row.id)
      ElMessage.success('删除成功')
      loadAccounts()  // 刷新列表
    } catch (error: any) {
      // 为什么判断 error !== 'cancel'？
      // - 用户点击取消时，error 是 'cancel'
      // - 不需要显示错误提示
      if (error !== 'cancel') {
        ElMessage.error(error.message || '删除失败')
      }
    }
  }
  
  /**
   * 获取账户类型名称
   * 
   * 为什么使用函数？
   * - 代码复用：多处需要使用
   * - 易于维护：修改一处即可
   */
  function getAccountTypeName(type: number): string {
    const typeMap: Record<number, string> = {
      1: '银行卡',
      2: '支付宝',
      3: '微信',
      4: '现金',
      5: '其他',
    }
    return typeMap[type] || '未知'
  }
  
  /**
   * 获取账户类型标签类型
   * 
   * 为什么不同类型使用不同颜色？
   * - 视觉区分：更容易识别
   * - 用户体验：更友好
   */
  function getAccountTypeTagType(type: number): string {
    const typeMap: Record<number, string> = {
      1: 'primary',   // 蓝色
      2: 'success',  // 绿色
      3: 'warning',  // 橙色
      4: 'info',     // 灰色
      5: '',         // 默认
    }
    return typeMap[type] || ''
  }
  
  /**
   * 格式化金额
   * 
   * 为什么需要格式化？
   * - 千分位分隔符：更易读
   * - 保留两位小数：统一格式
   */
  function formatAmount(amount: number): string {
    if (amount == null) return '0.00'
    return amount.toLocaleString('zh-CN', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2,
    })
  }
  
  /**
   * 格式化日期时间
   * 
   * 为什么需要格式化？
   * - 后端返回的是 ISO 格式
   * - 前端需要显示为易读格式
   */
  function formatDateTime(dateTime: string): string {
    if (!dateTime) return ''
    const date = new Date(dateTime)
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    const hours = String(date.getHours()).padStart(2, '0')
    const minutes = String(date.getMinutes()).padStart(2, '0')
    return `${year}-${month}-${day} ${hours}:${minutes}`
  }
  
  // ========== 生命周期 ==========
  
  /**
   * 为什么使用 onMounted？
   * - 组件挂载后执行
   * - 此时 DOM 已准备好
   * - 适合加载数据
   */
  onMounted(() => {
    loadAccounts()
  })
  </script>
  
  <style scoped>
  /**
   * 为什么使用 scoped？
   * - 样式只作用于当前组件
   * - 避免样式污染
   * - 提高可维护性
   */
  .finance-account-page { padding: 12px; }
  .finance-account-page :deep(.el-card){ border-radius:14px; border:1px solid #e5e7eb; }
  .page-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 16px;
    flex-wrap: wrap;
    margin-bottom: 18px;
  }
  .page-header h2 { margin: 0; font-size: 22px; color: #0f172a; }
  .page-header p { margin: 6px 0 0; font-size: 14px; color: #94a3b8; }
  .page-actions { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
  .back-btn {
    border-radius: 12px;
    border: 1px solid #e2e8f0;
    color: #475569;
    font-weight: 600;
  }
  .back-btn:hover {
    border-color: #93c5fd;
    color: #2563eb;
    background: #eff6ff;
  }
  .page-header-spacer { height: 0; }
  
  .amount-text {
    font-weight: 600;
    color: #409eff;
  }

  .default-cell {
    display: flex;
    align-items: center;
    gap: 8px;
  }

  .default-tag {
    margin-left: 2px;
  }
  </style>