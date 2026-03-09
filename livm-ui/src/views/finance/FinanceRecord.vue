<template>
    <div class="finance-record-page">
      <!-- 预算使用情况卡片 -->
      <el-card v-if="budgetStatus.length > 0" shadow="never" :class="['budget-status-card', { 'has-warning': hasBudgetWarning }]">
        <template #header>
          <div class="budget-status-header">
            <el-icon><Tickets /></el-icon>
            <span>{{ hasBudgetWarning ? '预算预警' : '当前预算使用情况' }}</span>
            <el-tag v-if="hasBudgetWarning" type="warning" size="small" style="margin-left: 8px">
              {{ warningCount }}个预警
            </el-tag>
          </div>
        </template>
        <div class="budget-status-list">
          <div
            v-for="status in budgetStatus"
            :key="status.id"
            class="budget-status-item"
            :class="{ 'is-warning': status.percentage >= 80 }"
          >
            <div class="status-info">
              <div class="status-title">
                {{ status.categoryName || '总预算' }}
                <el-tag
                  v-if="status.percentage >= 80"
                  :type="status.percentage >= 100 ? 'danger' : 'warning'"
                  size="small"
                  style="margin-left: 8px"
                >
                  {{ status.percentage >= 100 ? '超预算' : '接近预算' }}
                </el-tag>
              </div>
              <div class="status-desc">
                {{ status.budgetType === 1 ? '月度预算' : '年度预算' }}
                {{ status.budgetYear }}{{ status.budgetMonth ? `年${status.budgetMonth}月` : '年' }}
              </div>
            </div>
            <div class="status-progress">
              <el-progress
                :percentage="status.percentage"
                :color="getProgressColor(status.percentage)"
                :stroke-width="8"
              />
              <div class="progress-text">
                已用：{{ formatAmount(status.actualAmount) }} / 预算：{{ formatAmount(status.budgetAmount) }}
                ({{ status.percentage.toFixed(1) }}%)
              </div>
            </div>
          </div>
        </div>
      </el-card>

      <el-card shadow="never">
        <template #header>
          <div class="page-header">
            <h2>收支记录</h2>
            <el-button type="primary" @click="openCreateDialog">
              <el-icon><Plus /></el-icon>
              新建记录
            </el-button>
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
              
              <el-form-item label="日期范围">
                <el-date-picker
                  v-model="dateRange"
                  type="daterange"
                  range-separator="至"
                  start-placeholder="开始日期"
                  end-placeholder="结束日期"
                  format="YYYY-MM-DD"
                  value-format="YYYY-MM-DD"
                  style="width: 240px"
                />
              </el-form-item>
              
              <el-form-item>
                <el-button type="primary" @click="handleSearch">查询</el-button>
                <el-button @click="handleReset">重置</el-button>
              </el-form-item>
            </el-form>
          </div>
        </template>
  
        <!-- 记录列表表格 -->
        <el-table
          v-loading="loading"
          :data="tableData"
          border
          style="width: 100%"
        >
          <el-table-column prop="recordDate" label="日期" width="120" />
          
          <el-table-column prop="recordType" label="类型" width="80">
            <template #default="{ row }">
              <el-tag :type="row.recordType === 1 ? 'success' : 'danger'" size="small">
                {{ row.recordType === 1 ? '收入' : '支出' }}
              </el-tag>
            </template>
          </el-table-column>
          
          <el-table-column prop="amount" label="金额" width="120">
            <template #default="{ row }">
              <span
                :class="row.recordType === 1 ? 'amount-income' : 'amount-expense'"
              >
                {{ row.recordType === 1 ? '+' : '-' }}{{ formatAmount(row.amount) }}
              </span>
            </template>
          </el-table-column>
          
          <el-table-column prop="accountName" label="账户" width="120" />
          
          <el-table-column prop="categoryName" label="分类" width="120" />
          
          <el-table-column prop="remark" label="备注" min-width="200" show-overflow-tooltip />
          
          <el-table-column prop="createTime" label="创建时间" width="180">
            <template #default="{ row }">
              {{ formatDateTime(row.createTime) }}
            </template>
          </el-table-column>
          
          <el-table-column label="操作" width="150" fixed="right">
            <template #default="{ row }">
              <el-button type="primary" link size="small" @click="openEditDialog(row)">
                编辑
              </el-button>
              <el-button type="danger" link size="small" @click="handleDelete(row)">
                删除
              </el-button>
            </template>
          </el-table-column>
        </el-table>
  
        <!-- 分页 -->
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
  
  <script setup lang="ts">
  import { ref, reactive, computed, onMounted, watch } from 'vue'
  import { ElMessage, ElMessageBox, FormInstance, FormRules } from 'element-plus'
  import { Plus, Tickets } from '@element-plus/icons-vue'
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
  
  // ========== 响应式数据 ==========
  
  const loading = ref(false)
  const tableData = ref<any[]>([])
  const pageNum = ref(1)
  const pageSize = ref(10)
  const total = ref(0)
  
  const accountList = ref<FinanceAccount[]>([])
  const categoryList = ref<FinanceCategory[]>([])
  const budgetStatus = ref<any[]>([])
  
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

  const hasBudgetWarning = computed(() => {
    return budgetStatus.value.some((status) => status.percentage >= 80)
  })

  const warningCount = computed(() => {
    return budgetStatus.value.filter((status) => status.percentage >= 80).length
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
      const now = new Date()
      const year = now.getFullYear()
      const month = now.getMonth() + 1
      
      // 获取当前月份的预算
      const budgets = await listBudgets(year, month)
      if (!budgets || budgets.length === 0) {
        budgetStatus.value = []
        return
      }
      
      // 计算日期范围
      const startDate = `${year}-${String(month).padStart(2, '0')}-01`
      const endDate = new Date(year, month, 0).toISOString().split('T')[0]
      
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

  /**
   * 加载记录列表
   */
  async function loadRecords() {
    loading.value = true
    try {
      const res: any = await pageRecords({
        pageNum: pageNum.value,
        pageSize: pageSize.value,
        accountId: query.accountId,
        categoryId: query.categoryId,
        recordType: query.recordType,
        startDate: query.startDate,
        endDate: query.endDate,
      })
      
      // 为什么需要处理数据？
      // - 后端返回的是分页对象
      // - 需要提取 records 和 total
      tableData.value = res?.records || []
      total.value = res?.total || 0
      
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
    } else {
      query.startDate = undefined
      query.endDate = undefined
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
    query.startDate = undefined
    query.endDate = undefined
    dateRange.value = null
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
  
  // ========== 生命周期 ==========
  
  onMounted(async () => {
    // 为什么并行加载？
    // - 提高加载速度
    // - 账户和分类互不依赖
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
  .finance-record-page { padding: 4px; }
  .finance-record-page :deep(.el-card){ border-radius:14px; border:1px solid #e5e7eb; }
  .page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; }
  .page-header h2 { margin: 0; font-size: 22px; color: #0f172a; }
  .filter-bar { margin-top: 16px; padding: 14px 14px 0; border-radius: 12px; background: #f8fafc; border: 1px solid #e5e7eb; }
  
  .pagination-bar {
    margin-top: 16px;
    display: flex;
    justify-content: flex-end;
  }
  
  .amount-income {
    color: #67c23a;
    font-weight: 600;
  }
  
  .amount-expense {
    color: #f56c6c;
    font-weight: 600;
  }

  .budget-status-card {
    margin-bottom: 16px;
    border-left: 4px solid #409eff;
    transition: all 0.3s;
  }

  .budget-status-card.has-warning {
    border-left-color: #e6a23c;
    box-shadow: 0 2px 12px rgba(230, 162, 60, 0.2);
  }

  .budget-status-header {
    display: flex;
    align-items: center;
    gap: 8px;
    font-weight: 600;
    color: #409eff;
  }

  .budget-status-card.has-warning .budget-status-header {
    color: #e6a23c;
  }

  .budget-status-list {
    display: flex;
    flex-direction: column;
    gap: 16px;
  }

  .budget-status-item {
    padding: 12px;
    background: #f0f9ff;
    border-radius: 8px;
    border: 1px solid #d1ecf1;
    transition: all 0.3s;
  }

  .budget-status-item.is-warning {
    background: #fef0e6;
    border-color: #fde2cd;
  }

  .status-info {
    margin-bottom: 12px;
  }

  .status-title {
    font-size: 16px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 4px;
    display: flex;
    align-items: center;
  }

  .status-desc {
    font-size: 13px;
    color: #909399;
  }

  .status-progress {
    margin-top: 8px;
  }

  .progress-text {
    font-size: 12px;
    color: #606266;
    margin-top: 4px;
  }
  </style>