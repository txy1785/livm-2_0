<template>
  <div class="finance-record-page">
    <div class="finance-record-header">
      <div>
        <h1>记账理财</h1>
        <p>追踪你的收支状况</p>
      </div>
      <div class="header-actions">
        <div class="shortcut-actions">
          <el-button class="shortcut-btn" @click="goTo('/finance/reports')">报表分析</el-button>
          <el-button class="shortcut-btn" @click="goTo('/finance/budgets')">预算管理</el-button>
          <el-button class="shortcut-btn" @click="goTo('/finance/accounts')">账户管理</el-button>
        </div>
        <el-button type="primary" class="primary-action" @click="openCreateDialog">
          <el-icon><Plus /></el-icon>
          记一笔
        </el-button>
      </div>
    </div>

    <div class="summary-cards">
      <div
        v-for="stat in summaryStats"
        :key="stat.title"
        class="summary-card"
        :class="[stat.type, stat.type === 'budget' ? getBudgetTone(stat.percentage) : '']"
      >
        <div class="summary-header">
          <span>{{ stat.title }}</span>
          <span class="summary-icon" :class="stat.type">
            <el-icon>
              <ArrowUp v-if="stat.type === 'income'" />
              <ArrowDown v-else-if="stat.type === 'expense'" />
              <Wallet v-else-if="stat.type === 'balance'" />
              <Tickets v-else />
            </el-icon>
          </span>
        </div>
        <div class="summary-value">{{ stat.value }}</div>
        <div v-if="stat.type === 'budget'" class="summary-progress">
          <el-progress
            :percentage="stat.percentage"
            :stroke-width="8"
            :color="getProgressColor(stat.percentage)"
            :show-text="false"
          />
          <div class="summary-progress-text">
            已用：{{ stat.usedText }} / 预算：{{ stat.totalText }}
            ({{ stat.percentage.toFixed(1) }}%)
          </div>
        </div>
      </div>
    </div>

    <el-card shadow="never" class="record-card">
      <template #header>
        <div class="record-card-header">
          <h2>收支记录</h2>
        </div>

        <!-- 筛选栏 -->
        <div class="filter-bar">
          <el-form :inline="true" :model="query">
            <el-form-item label="账户">
              <el-select
                v-model="query.accountId"
                placeholder="全部账户"
                clearable
                style="width: 150px"
              >
                <el-option
                  v-for="account in accountList"
                  :key="account.id"
                  :label="account.accountName"
                  :value="account.id"
                />
              </el-select>
            </el-form-item>

            <el-form-item label="分类">
              <el-select
                v-model="query.categoryId"
                placeholder="全部分类"
                clearable
                style="width: 150px"
              >
                <el-option
                  v-for="category in categoryList"
                  :key="category.id"
                  :label="category.categoryName"
                  :value="category.id"
                />
              </el-select>
            </el-form-item>

            <el-form-item label="类型">
              <el-select
                v-model="query.recordType"
                placeholder="全部类型"
                clearable
                style="width: 120px"
              >
                <el-option label="收入" :value="1" />
                <el-option label="支出" :value="2" />
              </el-select>
            </el-form-item>

            <el-form-item label="月份">
              <el-date-picker
                v-model="monthPicker"
                type="month"
                placeholder="选择月份"
                format="YYYY-MM"
                value-format="YYYY-MM"
                style="width: 160px"
                @change="handleMonthChange"
              />
            </el-form-item>

            <el-form-item>
              <el-button @click="advancedVisible = true">精确日期</el-button>
            </el-form-item>

            <el-form-item>
              <el-button type="primary" @click="handleSearch">查询</el-button>
              <el-button @click="handleReset">重置</el-button>
            </el-form-item>
          </el-form>
        </div>

        <el-dialog
          v-model="advancedVisible"
          title="精确日期选择"
          width="520px"
          class="advanced-dialog"
        >
          <el-form label-width="90px">
            <el-form-item label="日期范围">
              <el-date-picker
                v-model="advancedRange"
                type="daterange"
                range-separator="至"
                start-placeholder="开始日期"
                end-placeholder="结束日期"
                format="YYYY-MM-DD"
                value-format="YYYY-MM-DD"
                style="width: 100%"
              />
            </el-form-item>
          </el-form>
          <template #footer>
            <el-button @click="advancedVisible = false">取消</el-button>
            <el-button type="primary" @click="applyAdvancedRange">应用</el-button>
          </template>
        </el-dialog>
      </template>

      <div class="record-list" v-loading="loading">
        <div v-if="!tableData.length" class="record-empty">
          暂无收支记录，点击右上角记一笔
        </div>
        <div v-else class="record-groups">
          <div v-for="date in sortedDates" :key="date" class="record-group">
            <div class="record-group-title">
              {{ formatDateLabel(date) }}
            </div>
            <div class="record-group-items">
              <div
                v-for="record in groupedRecords[date]"
                :key="record.id"
                class="record-item"
              >
                <div
                  class="record-icon"
                  :class="record.recordType === 1 ? 'income' : 'expense'"
                >
                  <el-icon>
                    <ArrowUp v-if="record.recordType === 1" />
                    <ArrowDown v-else />
                  </el-icon>
                </div>
                <div class="record-info">
                  <div class="record-badges">
                    <el-tag size="small" class="record-tag">
                      {{ record.categoryName || '未分类' }}
                    </el-tag>
                    <span class="record-account">{{ record.accountName || '未知账户' }}</span>
                  </div>
                  <div v-if="record.remark" class="record-remark">
                    {{ record.remark }}
                  </div>
                </div>
                <div class="record-meta">
                  <div
                    class="record-amount"
                    :class="record.recordType === 1 ? 'income' : 'expense'"
                  >
                    {{ record.recordType === 1 ? '+' : '-' }}¥{{ formatAmount(record.amount) }}
                  </div>
                  <div class="record-time">{{ formatTimeOnly(record.createTime) }}</div>
                </div>
                <div class="record-actions">
                  <el-button
                    class="record-action"
                    circle
                    @click="openEditDialog(record)"
                  >
                    <el-icon><Edit /></el-icon>
                  </el-button>
                  <el-button
                    class="record-action danger"
                    circle
                    @click="handleDelete(record)"
                  >
                    <el-icon><Delete /></el-icon>
                  </el-button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div class="pagination-bar">
        <el-pagination
          background
          layout="prev, pager, next, jumper, ->, total"
          :current-page="pageNum"
          :page-size="pageSize"
          :total="total"
          @current-change="handlePageChange"
        />
      </div>
    </el-card>

    <!-- 新建/编辑记录对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑记录' : '新建记录'"
      width="520px"
    >
      <el-form
        :model="form"
        :rules="rules"
        ref="formRef"
        label-width="100px"
      >
        <el-form-item label="记录类型" prop="recordType">
          <el-radio-group v-model="form.recordType">
            <el-radio :value="1">收入</el-radio>
            <el-radio :value="2">支出</el-radio>
          </el-radio-group>
        </el-form-item>

        <el-form-item label="账户" prop="accountId">
          <el-select
            v-model="form.accountId"
            placeholder="请选择账户"
            style="width: 100%"
          >
            <el-option
              v-for="account in accountList"
              :key="account.id"
              :label="account.accountName"
              :value="account.id"
            />
          </el-select>
        </el-form-item>

        <el-form-item label="分类" prop="categoryId">
          <el-select
            v-model="form.categoryId"
            placeholder="请选择分类"
            style="width: 100%"
          >
            <el-option
              v-for="category in filteredCategories"
              :key="category.id"
              :label="category.categoryName"
              :value="category.id"
            />
          </el-select>
        </el-form-item>

        <el-form-item label="金额" prop="amount">
          <el-input-number
            v-model="form.amount"
            :precision="2"
            :step="0.01"
            :min="0.01"
            style="width: 100%"
            placeholder="请输入金额"
          />
        </el-form-item>

        <el-form-item label="记录日期" prop="recordDate">
          <el-date-picker
            v-model="form.recordDate"
            type="date"
            placeholder="选择日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            style="width: 100%"
          />
        </el-form-item>

        <el-form-item label="备注">
          <el-input
            v-model="form.remark"
            type="textarea"
            :rows="3"
            placeholder="请输入备注（可选）"
            maxlength="500"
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
  </div>
</template>

<script lang="ts">
export default {
  name: 'FinanceRecord',
}
</script>
  
  <script setup lang="ts">
  import { ref, reactive, computed, onMounted, watch } from 'vue'
  import { useRouter } from 'vue-router'
  import { ElMessage, ElMessageBox, FormInstance, FormRules } from 'element-plus'
  import { Plus, Tickets, ArrowUp, ArrowDown, Wallet, Edit, Delete } from '@element-plus/icons-vue'
  import type { FinanceRecord, FinanceRecordDTO } from '@/api/finance/record'
  import type { FinanceAccount } from '@/api/finance/account'
  import type { FinanceCategory } from '@/api/finance/category'
  import {
    pageRecords,
    createRecord,
    updateRecord,
    deleteRecord,
  } from '@/api/finance/record'
  import { listAccounts } from '@/api/finance/account'
  import { listCategoriesByType } from '@/api/finance/category'
  import { listBudgets } from '@/api/finance/budget'
  import { sumAmountByCategory } from '@/api/finance/record'
  
  const router = useRouter()

  function goTo(path: string) {
    router.push(path)
  }

  // ========== 响应式数据 ==========
  
  const loading = ref(false)
  const tableData = ref<any[]>([])
  const pageNum = ref(1)
  const pageSize = ref(10)
  const total = ref(0)
  
  const accountList = ref<FinanceAccount[]>([])
  const categoryList = ref<FinanceCategory[]>([])
  const budgetStatus = ref<any[]>([])
  const totalIncome = ref(0)
  const totalSpend = ref(0)
  const totalBalance = ref(0)
  
  const dialogVisible = ref(false)
  const dialogLoading = ref(false)
  const isEdit = ref(false)
  const formRef = ref<FormInstance>()
  
  // 查询条件
  const query = reactive({
    accountId: undefined as number | undefined,
    categoryId: undefined as number | undefined,
    recordType: undefined as number | undefined,
    startDate: undefined as string | undefined,
    endDate: undefined as string | undefined,
  })
  
  // 日期范围（用于日期选择器）
  const dateRange = ref<[string, string] | null>(null)
  const monthPicker = ref('')
  const advancedVisible = ref(false)
  const advancedRange = ref<[string, string] | null>(null)
  
  // 表单数据
  const form = reactive<FinanceRecordDTO>({
    accountId: 0,
    categoryId: 0,
    recordType: 1,
    amount: 0,
    recordDate: '',
    remark: '',
  })
  
  // 表单验证规则
  const rules: FormRules = {
    accountId: [
      { required: true, message: '请选择账户', trigger: 'change' },
    ],
    categoryId: [
      { required: true, message: '请选择分类', trigger: 'change' },
    ],
    recordType: [
      { required: true, message: '请选择记录类型', trigger: 'change' },
    ],
    amount: [
      { required: true, message: '请输入金额', trigger: 'blur' },
      { type: 'number', min: 0.01, message: '金额必须大于0', trigger: 'blur' },
    ],
    recordDate: [
      { required: true, message: '请选择记录日期', trigger: 'change' },
    ],
  }
  
  // ========== 计算属性 ==========
  
  /**
   * 为什么使用 computed？
   * - 根据 recordType 动态过滤分类
   * - 自动更新：recordType 变化时自动更新
   * - 性能优化：只有依赖变化时才重新计算
   */
  const filteredCategories = computed(() => {
    if (!form.recordType) return []
    return categoryList.value.filter(
      (cat) => cat.categoryType === form.recordType
    )
  })

  const summaryStats = computed(() => {
    const monthBudgets = budgetStatus.value.filter((status) => status.budgetType === 1)
    const monthBudget = monthBudgets.reduce(
      (sum, status) => sum + Number(status.budgetAmount || 0),
      0
    )
    const budgetUsed = monthBudgets.reduce(
      (sum, status) => sum + Number(status.actualAmount || 0),
      0
    )
    const percentage = monthBudget > 0 ? (budgetUsed / monthBudget) * 100 : 0

    return [
      {
        title: '本月收入',
        value: `¥${formatAmount(totalIncome.value)}`,
        type: 'income',
      },
      {
        title: '本月支出',
        value: `¥${formatAmount(totalSpend.value)}`,
        type: 'expense',
      },
      {
        title: '本月结余',
        value: `¥${formatAmount(totalBalance.value)}`,
        type: 'balance',
      },
      {
        title: '本月预算',
        value: `¥${formatAmount(monthBudget)}`,
        type: 'budget',
        percentage: Math.min(percentage, 100),
        usedText: formatAmount(budgetUsed),
        totalText: formatAmount(monthBudget),
      },
    ]
  })

  const groupedRecords = computed(() => {
    return tableData.value.reduce((groups: Record<string, any[]>, record) => {
      const date = record.recordDate
      if (!groups[date]) {
        groups[date] = []
      }
      groups[date].push(record)
      return groups
    }, {})
  })

  const sortedDates = computed(() => {
    return Object.keys(groupedRecords.value).sort(
      (a, b) => new Date(b).getTime() - new Date(a).getTime()
    )
  })
  
  // ========== 方法 ==========
  
  /**
   * 加载账户列表
   */
  async function loadAccounts() {
    try {
      const res = await listAccounts()
      accountList.value = Array.isArray(res) ? res : []
    } catch (error: any) {
      ElMessage.error(error.message || '加载账户列表失败')
    }
  }
  
  /**
   * 加载分类列表
   */
  async function loadCategories() {
    try {
      // 加载收入和支出分类
      const [incomeCats, expenseCats] = await Promise.all([
        listCategoriesByType(1),
        listCategoriesByType(2),
      ])
      categoryList.value = [
        ...(Array.isArray(incomeCats) ? incomeCats : []),
        ...(Array.isArray(expenseCats) ? expenseCats : []),
      ]
    } catch (error: any) {
      ElMessage.error(error.message || '加载分类列表失败')
    }
  }
  
  /**
   * 加载预算使用情况
   */
  async function loadBudgetStatus() {
    try {
      const [startDate, endDate] = dateRange.value ?? getCurrentMonthRange()
      const [yearStr, monthStr] = startDate.split('-')
      const year = Number(yearStr)
      const month = Number(monthStr)
      
      // 获取当前月份的预算
      const budgets = await listBudgets(year, month)
      if (!budgets || budgets.length === 0) {
        budgetStatus.value = []
        return
      }
      
      // 获取支出统计
      const expenseByCategory = await sumAmountByCategory(2, startDate, endDate)
      
      // 计算预算使用情况
      const statusList: any[] = []
      for (const budget of budgets) {
        const actualAmount = budget.categoryId
          ? (expenseByCategory[budget.categoryId] || 0)
          : Object.values(expenseByCategory).reduce((sum: number, val: number) => sum + val, 0)
        
        const percentage = budget.budgetAmount > 0
          ? (actualAmount / budget.budgetAmount) * 100
          : 0
        
        statusList.push({
          ...budget,
          actualAmount,
          percentage: Math.min(percentage, 100),
          categoryName: budget.categoryName || '总预算',
        })
      }
      
      budgetStatus.value = statusList
    } catch (error: any) {
      console.error('加载预算使用情况失败', error)
      budgetStatus.value = []
    }
  }

  /**
   * 获取进度条颜色
   */
  function getProgressColor(percentage: number): string {
    if (percentage < 80) return '#67c23a'  // 绿色
    if (percentage < 100) return '#e6a23c'  // 黄色
    return '#f56c6c'  // 红色
  }

  function getCurrentMonthRange(): [string, string] {
    const now = new Date()
    const year = now.getFullYear()
    const month = now.getMonth()
    const start = new Date(year, month, 1)
    const end = new Date(year, month + 1, 0)
    const startDate = `${year}-${String(month + 1).padStart(2, '0')}-01`
    const endDate = `${year}-${String(month + 1).padStart(2, '0')}-${String(end.getDate()).padStart(2, '0')}`
    return [startDate, endDate]
  }

  function setCurrentMonthRange() {
    const [startDate, endDate] = getCurrentMonthRange()
    dateRange.value = [startDate, endDate]
    query.startDate = startDate
    query.endDate = endDate
    monthPicker.value = startDate.slice(0, 7)
  }

  function getMonthRange(monthValue: string): [string, string] {
    if (!monthValue) return getCurrentMonthRange()
    const [yearStr, monthStr] = monthValue.split('-')
    const year = Number(yearStr)
    const month = Number(monthStr)
    if (!year || !month) return getCurrentMonthRange()
    const startDate = `${year}-${String(month).padStart(2, '0')}-01`
    const endDate = new Date(year, month, 0)
    const endDateStr = `${year}-${String(month).padStart(2, '0')}-${String(endDate.getDate()).padStart(2, '0')}`
    return [startDate, endDateStr]
  }

  function handleMonthChange(monthValue: string) {
    if (!monthValue) {
      setCurrentMonthRange()
      loadBudgetStatus()
      return
    }
    const [startDate, endDate] = getMonthRange(monthValue)
    dateRange.value = [startDate, endDate]
    query.startDate = startDate
    query.endDate = endDate
    advancedRange.value = null
    loadBudgetStatus()
  }

  function applyAdvancedRange() {
    if (!advancedRange.value || advancedRange.value.length !== 2) {
      advancedVisible.value = false
      return
    }
    const [startDate, endDate] = advancedRange.value
    query.startDate = startDate
    query.endDate = endDate
    dateRange.value = [startDate, endDate]
    monthPicker.value = startDate.slice(0, 7)
    advancedVisible.value = false
    loadBudgetStatus()
  }

  function syncQueryRange() {
    if (advancedRange.value && advancedRange.value.length === 2) {
      const [startDate, endDate] = advancedRange.value
      query.startDate = startDate
      query.endDate = endDate
      dateRange.value = [startDate, endDate]
      monthPicker.value = startDate.slice(0, 7)
      loadBudgetStatus()
      return
    }
    if (monthPicker.value) {
      const [startDate, endDate] = getMonthRange(monthPicker.value)
      query.startDate = startDate
      query.endDate = endDate
      dateRange.value = [startDate, endDate]
      loadBudgetStatus()
      return
    }
    setCurrentMonthRange()
    loadBudgetStatus()
  }

  /**
   * 加载记录列表
   */
  async function loadRecords() {
    loading.value = true
    try {
      const res = await pageRecords({
        pageNum: pageNum.value,
        pageSize: pageSize.value,
        accountId: query.accountId,
        categoryId: query.categoryId,
        recordType: query.recordType,
        startDate: query.startDate,
        endDate: query.endDate,
      })

      const pageData = res?.pageData
      tableData.value = pageData?.records || []
      total.value = pageData?.total || 0
      totalIncome.value = Number(res?.totalIncome || 0)
      totalSpend.value = Number(res?.totalSpend || 0)
      totalBalance.value = Number(res?.totalBalance || 0)

      // 为什么需要补充账户和分类名称？
      // - 后端可能只返回 ID
      // - 前端需要显示名称
      tableData.value = tableData.value.map((record) => {
        const account = accountList.value.find((a) => a.id === record.accountId)
        const category = categoryList.value.find((c) => c.id === record.categoryId)
        return {
          ...record,
          accountName: account?.accountName || '未知账户',
          categoryName: category?.categoryName || '未知分类',
        }
      })
    } catch (error: any) {
      ElMessage.error(error.message || '加载记录列表失败')
      tableData.value = []
      total.value = 0
      totalIncome.value = 0
      totalSpend.value = 0
      totalBalance.value = 0
    } finally {
      loading.value = false
    }
  }
  
  /**
   * 处理日期范围变化
   * 
   * 为什么使用 watch？
   * - 监听 dateRange 变化
   * - 自动更新 query 中的 startDate 和 endDate
   */
  watch(dateRange, (newVal) => {
    if (newVal && newVal.length === 2) {
      query.startDate = newVal[0]
      query.endDate = newVal[1]
    }
  })
  
  /**
   * 处理记录类型变化
   * 
   * 为什么需要重置分类？
   * - 收入类型只能选择收入分类
   * - 支出类型只能选择支出分类
   * - 切换类型时需要清空已选分类
   */
  watch(() => form.recordType, () => {
    form.categoryId = 0  // 重置分类
  })
  
  /**
   * 查询
   */
  function handleSearch() {
    syncQueryRange()
    pageNum.value = 1  // 重置到第一页
    loadRecords()
  }
  
  /**
   * 重置
   */
  function handleReset() {
    query.accountId = undefined
    query.categoryId = undefined
    query.recordType = undefined
    advancedRange.value = null
    setCurrentMonthRange()
    pageNum.value = 1
    loadRecords()
  }
  
  /**
   * 分页变化
   */
  function handlePageChange(page: number) {
    pageNum.value = page
    loadRecords()
  }
  
  /**
   * 打开新建对话框
   */
  function openCreateDialog() {
    isEdit.value = false
    resetForm()
    dialogVisible.value = true
  }
  
  /**
   * 打开编辑对话框
   */
  function openEditDialog(row: any) {
    isEdit.value = true
    form.id = row.id
    form.accountId = row.accountId
    form.categoryId = row.categoryId
    form.recordType = row.recordType
    form.amount = row.amount
    form.recordDate = row.recordDate
    form.remark = row.remark || ''
    dialogVisible.value = true
  }
  
  /**
   * 重置表单
   */
  function resetForm() {
    form.id = undefined
    form.accountId = 0
    form.categoryId = 0
    form.recordType = 1
    form.amount = 0
    form.recordDate = new Date().toISOString().split('T')[0]  // 默认今天
    form.remark = ''
    formRef.value?.clearValidate()
  }
  
  /**
   * 提交表单
   */
  async function handleSubmit() {
    if (!formRef.value) return
    
    await formRef.value.validate(async (valid) => {
      if (!valid) return
      
      dialogLoading.value = true
      try {
        if (isEdit.value && form.id) {
          await updateRecord(form.id, form)
          ElMessage.success('更新成功')
        } else {
          await createRecord(form)
          ElMessage.success('创建成功')
        }
        
      dialogVisible.value = false
      await loadRecords()
      // 如果是支出记录，刷新预算状态
      if (form.recordType === 2) {
        await loadBudgetStatus()
      }
    } catch (error: any) {
      ElMessage.error(error.message || '保存失败')
    } finally {
      dialogLoading.value = false
    }
  })
}
  
  /**
   * 删除记录
   */
  async function handleDelete(row: FinanceRecord) {
    try {
      await ElMessageBox.confirm(
        `确定要删除这条记录吗？`,
        '提示',
        {
          type: 'warning',
        }
      )
      
      await deleteRecord(row.id)
      ElMessage.success('删除成功')
      loadRecords()
    } catch (error: any) {
      if (error !== 'cancel') {
        ElMessage.error(error.message || '删除失败')
      }
    }
  }
  
  /**
   * 格式化金额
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

  function formatTimeOnly(dateTime: string): string {
    if (!dateTime) return ''
    const date = new Date(dateTime)
    const hours = String(date.getHours()).padStart(2, '0')
    const minutes = String(date.getMinutes()).padStart(2, '0')
    return `${hours}:${minutes}`
  }

  function formatDateLabel(dateString: string): string {
    if (!dateString) return ''
    const [year, month, day] = dateString.split('-').map(Number)
    if (!year || !month || !day) return ''
    const date = new Date(year, month - 1, day)
    return date.toLocaleDateString('zh-CN', { month: 'short', day: 'numeric' })
  }

  function getBudgetTone(percentage = 0): string {
    if (percentage < 60) return 'budget-safe'
    if (percentage < 85) return 'budget-warning'
    return 'budget-danger'
  }
  
  // ========== 生命周期 ==========
  
  onMounted(async () => {
    // 为什么并行加载？
    // - 提高加载速度
    // - 账户和分类互不依赖
    setCurrentMonthRange()
    await Promise.all([loadAccounts(), loadCategories()])
    await Promise.all([loadRecords(), loadBudgetStatus()])
  })

  // 监听记录变化，刷新预算状态
  watch([() => tableData.value.length, () => query.recordType], () => {
    if (query.recordType === 2 || query.recordType === undefined) {
      loadBudgetStatus()
    }
  })
  </script>
  
  <style scoped>
  .finance-record-page {
    padding: 12px;
    display: flex;
    flex-direction: column;
    gap: 16px;
  }

  .finance-record-page :deep(.el-card) {
    border-radius: 16px;
    border: 1px solid #e8eef6;
    box-shadow: 0 1px 2px rgba(15, 23, 42, 0.05);
  }

  .finance-record-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
  }

  .header-actions {
    display: flex;
    align-items: center;
    gap: 12px;
    flex-wrap: wrap;
    justify-content: flex-end;
  }

  .shortcut-actions {
    display: flex;
    align-items: center;
    gap: 10px;
    flex-wrap: wrap;
  }

  .shortcut-btn {
    border-radius: 12px;
    border: 1px solid #e2e8f0;
    color: #475569;
    background: #ffffff;
    font-weight: 600;
    padding: 6px 14px;
  }

  .shortcut-btn:hover {
    border-color: #93c5fd;
    color: #2563eb;
    background: #eff6ff;
  }

  .finance-record-header h1 {
    margin: 0;
    font-size: 22px;
    font-weight: 600;
    color: #0f172a;
  }

  .finance-record-header p {
    margin: 6px 0 0;
    color: #94a3b8;
    font-size: 14px;
  }

  .primary-action {
    border-radius: 12px;
    padding: 8px 18px;
    font-weight: 600;
  }

  @media (max-width: 1200px) {
    .summary-cards {
      grid-template-columns: repeat(2, minmax(0, 1fr));
    }
  }

  @media (max-width: 768px) {
    .summary-cards {
      grid-template-columns: 1fr;
    }
  }

  .summary-cards {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    gap: 16px;
  }

  .summary-card {
    padding: 18px 20px;
    border-radius: 18px;
    background: #ffffff;
    border: 1px solid #eadfce;
    box-shadow: 0 1px 2px rgba(15, 23, 42, 0.04);
  }

  .summary-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-size: 14px;
    color: #8b7b6a;
  }

  .summary-icon {
    width: 32px;
    height: 32px;
    border-radius: 999px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #fdf1e6;
    color: #e07b2f;
  }

  .summary-icon.income {
    background: #ecfdf3;
    color: #16a34a;
  }

  .summary-icon.expense {
    background: #fff1f2;
    color: #e11d48;
  }

  .summary-icon.balance {
    background: #eff6ff;
    color: #2563eb;
  }

  .summary-value {
    margin-top: 14px;
    font-size: 22px;
    font-weight: 700;
  }

  .summary-card.income .summary-value {
    color: #16a34a;
  }

  .summary-card.expense .summary-value {
    color: #e11d48;
  }

  .summary-card.balance .summary-value {
    color: #2563eb;
  }

  .summary-card.budget .summary-value {
    color: #e07b2f;
  }

  .summary-card.budget-safe {
    border-color: #d9f5e3;
    background: #f6fdf9;
  }

  .summary-card.budget-warning {
    border-color: #fde1c8;
    background: #fffaf3;
  }

  .summary-card.budget-danger {
    border-color: #f8c7c7;
    background: #fff5f5;
  }

  .summary-card.budget-safe .summary-icon {
    background: #ecfdf3;
    color: #16a34a;
  }

  .summary-card.budget-warning .summary-icon {
    background: #fff7ed;
    color: #f97316;
  }

  .summary-card.budget-danger .summary-icon {
    background: #fff1f2;
    color: #e11d48;
  }

  .summary-card.budget-safe .summary-value {
    color: #16a34a;
  }

  .summary-card.budget-warning .summary-value {
    color: #f97316;
  }

  .summary-card.budget-danger .summary-value {
    color: #e11d48;
  }

  .summary-progress {
    margin-top: 12px;
  }

  .summary-progress-text {
    margin-top: 6px;
    font-size: 12px;
    color: #94a3b8;
  }

  .summary-card.budget :deep(.el-progress__text) {
    color: #e07b2f;
  }

  .summary-card.budget :deep(.el-progress-bar__inner) {
    transition: background-color 0.3s ease;
  }

  .record-card :deep(.el-card__header) {
    padding: 20px 22px 0;
  }

  .record-card :deep(.el-card__body) {
    padding: 16px 22px 20px;
  }

  .record-card-header h2 {
    margin: 0;
    font-size: 18px;
    font-weight: 600;
    color: #0f172a;
  }

  .filter-bar {
    margin-top: 16px;
    padding: 12px 0 0;
    border-radius: 12px;
    background: transparent;
    border: none;
  }

  .filter-bar :deep(.el-form-item__label) {
    color: #7c6f60;
    font-weight: 600;
  }

  .filter-bar :deep(.el-input__wrapper),
  .filter-bar :deep(.el-select__wrapper),
  .filter-bar :deep(.el-date-editor) {
    border-radius: 10px;
    background: #ffffff;
    box-shadow: none;
    border: 1px solid #eadfce;
  }

  .filter-bar :deep(.el-input__wrapper.is-focus),
  .filter-bar :deep(.el-select__wrapper.is-focus),
  .filter-bar :deep(.el-date-editor.is-active) {
    border-color: #e7c9a1;
    box-shadow: 0 0 0 2px rgba(231, 201, 161, 0.3);
  }

  .filter-bar :deep(.el-button) {
    border-radius: 10px;
    border: 1px solid #eadfce;
    color: #6f5b41;
  }

  .filter-bar :deep(.el-button--primary) {
    border-color: #60a5fa;
    background: #3b82f6;
    color: #ffffff;
  }

  .record-list {
    display: flex;
    flex-direction: column;
    gap: 16px;
  }

  .record-empty {
    text-align: center;
    padding: 32px 0;
    color: #94a3b8;
    font-size: 14px;
  }

  .record-groups {
    display: flex;
    flex-direction: column;
    gap: 20px;
  }

  .record-group-title {
    margin-bottom: 12px;
    font-size: 13px;
    color: #9c8e7d;
    font-weight: 600;
  }

  .record-group-items {
    display: flex;
    flex-direction: column;
    gap: 14px;
  }

  .record-item {
    display: flex;
    align-items: center;
    gap: 16px;
    padding: 14px 18px;
    border-radius: 20px;
    border: 1px solid #eadfce;
    background: #fffaf3;
  }

  .record-icon {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 44px;
    height: 44px;
    border-radius: 50%;
    font-size: 20px;
  }

  .record-icon.income {
    background: #e6fbf2;
    color: #17b26a;
  }

  .record-icon.expense {
    background: #ffeef1;
    color: #f43f5e;
  }

  .record-info {
    flex: 1;
    min-width: 0;
  }

  .record-badges {
    display: flex;
    align-items: center;
    gap: 8px;
  }

  .record-tag {
    border-radius: 999px;
    background: #f4e9d8;
    border: none;
    color: #8b6b43;
    font-weight: 600;
  }

  .record-account {
    font-size: 13px;
    color: #9c8e7d;
  }

  .record-remark {
    margin-top: 4px;
    font-size: 13px;
    color: #9c8e7d;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .record-meta {
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: 4px;
  }

  .record-amount {
    font-size: 18px;
    font-weight: 600;
  }

  .record-amount.income {
    color: #18a957;
  }

  .record-amount.expense {
    color: #f43f5e;
  }

  .record-time {
    font-size: 12px;
    color: #b3a18c;
  }

  .record-actions {
    display: flex;
    align-items: center;
    gap: 8px;
  }

  .record-action {
    border: none;
    background: #f4e9d8;
    color: #8b6b43;
  }

  .record-action.danger {
    background: #ffe6ea;
    color: #f43f5e;
  }

  .record-action:hover {
    border: none;
    color: #5f4528;
    background: #f3dcc0;
  }

  .record-action.danger:hover {
    background: #ffd6dd;
    color: #e11d48;
  }

  .pagination-bar {
    margin-top: 16px;
    display: flex;
    justify-content: flex-end;
  }

  .budget-status-card {
    border-radius: 16px;
    border-left: 4px solid #3b82f6;
    transition: all 0.3s;
  }

  .budget-status-card.has-warning {
    border-left-color: #f97316;
    box-shadow: 0 2px 12px rgba(249, 115, 22, 0.18);
  }

  .budget-status-header {
    display: flex;
    align-items: center;
    gap: 8px;
    font-weight: 600;
    color: #3b82f6;
  }

  .budget-status-card.has-warning .budget-status-header {
    color: #f97316;
  }

  .budget-status-list {
    display: flex;
    flex-direction: column;
    gap: 16px;
  }

  .budget-status-item {
    padding: 12px;
    background: #f0f9ff;
    border-radius: 12px;
    border: 1px solid #dbeafe;
    transition: all 0.3s;
  }

  .budget-status-item.is-warning {
    background: #fff7ed;
    border-color: #ffedd5;
  }

  .status-info {
    margin-bottom: 12px;
  }

  .status-title {
    font-size: 15px;
    font-weight: 600;
    color: #1f2937;
    margin-bottom: 4px;
    display: flex;
    align-items: center;
  }

  .status-desc {
    font-size: 13px;
    color: #94a3b8;
  }

  .status-progress {
    margin-top: 8px;
  }

  .progress-text {
    font-size: 12px;
    color: #94a3b8;
    margin-top: 4px;
  }
  </style>