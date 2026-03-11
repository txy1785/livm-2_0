<template>
  <div class="finance-budget-page">
    <div class="page-header">
      <div>
        <h2>预算管理</h2>
        <p>规划每月/年度预算与执行</p>
      </div>
      <div class="page-actions">
        <el-button class="back-btn" @click="goTo('/finance/records')">返回记账理财</el-button>
        <el-button type="primary" @click="openCreateDialog">
          <el-icon><Plus /></el-icon>
          新建预算
        </el-button>
      </div>
    </div>

    <el-card shadow="never">
      <template #header>
        <!-- 筛选栏 -->
        <div class="filter-bar">
          <el-form :inline="true" :model="query">
            <el-form-item label="年份">
              <el-date-picker
                v-model="query.budgetYear"
                type="year"
                placeholder="选择年份"
                format="YYYY"
                value-format="YYYY"
                style="width: 120px"
              />
            </el-form-item>
            
            <el-form-item label="月份">
              <el-date-picker
                v-model="query.budgetMonth"
                type="month"
                placeholder="选择月份"
                format="YYYY-MM"
                value-format="YYYY-MM"
                style="width: 150px"
              />
            </el-form-item>
            
            <el-form-item>
              <el-button type="primary" @click="handleSearch">查询</el-button>
              <el-button @click="handleReset">重置</el-button>
            </el-form-item>
          </el-form>
        </div>
      </template>

      <!-- 预算列表 -->
      <el-table
        v-loading="loading"
        :data="budgetList"
        border
        style="width: 100%"
      >
        <el-table-column prop="budgetType" label="预算类型" width="100">
          <template #default="{ row }">
            <el-tag :type="row.budgetType === 1 ? 'warning' : 'success'" size="small">
              {{ row.budgetType === 1 ? '月度' : '年度' }}
            </el-tag>
          </template>
        </el-table-column>
        
        <el-table-column prop="budgetYear" label="年份" width="100" />
        
        <el-table-column prop="budgetMonth" label="月份" width="100">
          <template #default="{ row }">
            <span v-if="row.budgetMonth">{{ row.budgetMonth }}月</span>
            <span v-else class="text-muted">全年</span>
          </template>
        </el-table-column>
        
        <el-table-column prop="categoryName" label="分类" width="120">
          <template #default="{ row }">
            <span v-if="row.categoryName">{{ row.categoryName }}</span>
            <span v-else class="text-muted">总预算</span>
          </template>
        </el-table-column>
        
        <el-table-column prop="budgetAmount" label="预算金额" width="150">
          <template #default="{ row }">
            <span class="amount-text">{{ formatAmount(row.budgetAmount) }}</span>
          </template>
        </el-table-column>
        
        <el-table-column label="执行情况" width="200">
          <template #default="{ row }">
            <!-- 为什么显示执行情况？
            - 用户体验：直观看到预算执行情况
            - 决策支持：帮助用户了解预算使用情况
            -->
            <div v-if="row.actualAmount !== undefined">
              <el-progress
                :percentage="getProgress(row.budgetAmount, row.actualAmount)"
                :color="getProgressColor(row.budgetAmount, row.actualAmount)"
              />
              <div class="progress-text">
                已用：{{ formatAmount(row.actualAmount) }} / 
                预算：{{ formatAmount(row.budgetAmount) }}
              </div>
            </div>
            <span v-else class="text-muted">暂无数据</span>
          </template>
        </el-table-column>
        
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
    </el-card>

    <!-- 新建/编辑预算对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑预算' : '新建预算'"
      width="500px"
    >
      <el-form
        :model="form"
        :rules="rules"
        ref="formRef"
        label-width="100px"
      >
        <el-form-item label="预算类型" prop="budgetType">
          <el-radio-group v-model="form.budgetType">
            <el-radio :value="1">月度</el-radio>
            <el-radio :value="2">年度</el-radio>
          </el-radio-group>
        </el-form-item>
        
        <el-form-item label="年份" prop="budgetYear">
          <el-date-picker
            v-model="form.budgetYear"
            type="year"
            placeholder="选择年份"
            format="YYYY"
            value-format="YYYY"
            style="width: 100%"
          />
        </el-form-item>
        
        <el-form-item
          v-if="form.budgetType === 1"
          label="月份"
          prop="budgetMonth"
        >
          <el-date-picker
            v-model="form.budgetMonth"
            type="month"
            placeholder="选择月份"
            format="YYYY-MM"
            value-format="YYYY-MM"
            style="width: 100%"
          />
        </el-form-item>
        
        <el-form-item label="分类">
          <el-select
            v-model="form.categoryId"
            placeholder="不选择表示总预算"
            clearable
            style="width: 100%"
          >
            <el-option
              v-for="category in categoryList"
              :key="category.id"
              :label="category.categoryName"
              :value="category.id"
            />
          </el-select>
        </el-form-item>
        
        <el-form-item label="预算金额" prop="budgetAmount">
          <el-input-number
            v-model="form.budgetAmount"
            :precision="2"
            :step="0.01"
            :min="0.01"
            style="width: 100%"
            placeholder="请输入预算金额"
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
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox, FormInstance, FormRules } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import type { FinanceBudget, FinanceBudgetDTO } from '@/api/finance/budget'
import type { FinanceCategory } from '@/api/finance/category'
import {
  listBudgets,
  createBudget,
  updateBudget,
  deleteBudget,
} from '@/api/finance/budget'
import { listCategories } from '@/api/finance/category'
import { sumAmountByCategory } from '@/api/finance/record'

const loading = ref(false)
const budgetList = ref<any[]>([])
const categoryList = ref<FinanceCategory[]>([])
const router = useRouter()

const dialogVisible = ref(false)
const dialogLoading = ref(false)
const isEdit = ref(false)
const formRef = ref<FormInstance>()

const query = reactive({
  budgetYear: undefined as string | undefined,
  budgetMonth: undefined as string | undefined,
})

const form = reactive<FinanceBudgetDTO>({
  budgetType: 1,
  budgetAmount: 0,
  budgetYear: new Date().getFullYear().toString(),
  budgetMonth: undefined,
  categoryId: undefined,
})

const rules: FormRules = {
  budgetType: [
    { required: true, message: '请选择预算类型', trigger: 'change' },
  ],
  budgetYear: [
    { required: true, message: '请选择年份', trigger: 'change' },
  ],
  budgetMonth: [
    { required: true, message: '请选择月份', trigger: 'change' },
  ],
  budgetAmount: [
    { required: true, message: '请输入预算金额', trigger: 'blur' },
    { type: 'number', min: 0.01, message: '预算金额必须大于0', trigger: 'blur' },
  ],
}

/**
 * 监听预算类型变化
 * 为什么需要监听？
 * - 年度预算时，月份应该为 NULL
 * - 月度预算时，月份必填
 */
watch(() => form.budgetType, (newVal) => {
  if (newVal === 2) {
    // 年度预算，清空月份
    form.budgetMonth = undefined
  }
})

/**
 * 加载预算列表
 */
async function loadBudgets() {
  loading.value = true
  try {
    const year = query.budgetYear ? parseInt(query.budgetYear) : undefined
    const month = query.budgetMonth ? parseInt(query.budgetMonth.split('-')[1]) : undefined
    
    const res = await listBudgets(year, month)
    budgetList.value = Array.isArray(res) ? res : []
    
    // 加载执行情况（实际支出）
    await loadActualAmounts()
  } catch (error: any) {
    ElMessage.error(error.message || '加载预算列表失败')
    budgetList.value = []
  } finally {
    loading.value = false
  }
}

/**
 * 加载实际支出金额
 * 
 * 为什么需要加载实际支出？
 * - 计算预算执行情况
 * - 显示进度条
 */
async function loadActualAmounts() {
  try {
    // 获取当前年份和月份
    const now = new Date()
    const year = now.getFullYear()
    const month = now.getMonth() + 1
    
    // 计算日期范围
    const startDate = `${year}-${String(month).padStart(2, '0')}-01`
    const endDate = new Date(year, month, 0).toISOString().split('T')[0]
    
    // 获取支出统计（按分类）
    const expenseByCategory = await sumAmountByCategory(2, startDate, endDate)
    
    // 补充到预算列表中
    budgetList.value = budgetList.value.map((budget) => {
      if (budget.categoryId && expenseByCategory[budget.categoryId]) {
        budget.actualAmount = expenseByCategory[budget.categoryId]
      }
      return budget
    })
  } catch (error: any) {
    // 静默失败，不影响主流程
    console.error('加载实际支出失败', error)
  }
}

/**
 * 加载分类列表
 */
async function loadCategories() {
  try {
    const res = await listCategories()
    categoryList.value = Array.isArray(res) ? res : []
  } catch (error: any) {
    ElMessage.error(error.message || '加载分类列表失败')
  }
}

/**
 * 查询
 */
function handleSearch() {
  loadBudgets()
}

function goTo(path: string) {
  router.push(path)
}

/**
 * 重置
 */
function handleReset() {
  query.budgetYear = undefined
  query.budgetMonth = undefined
  loadBudgets()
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
function openEditDialog(row: FinanceBudget) {
  isEdit.value = true
  form.id = row.id
  form.budgetType = row.budgetType
  form.budgetAmount = row.budgetAmount
  form.budgetYear = row.budgetYear.toString()
  form.budgetMonth = row.budgetMonth ? row.budgetMonth.toString().padStart(2, '0') : undefined
  form.categoryId = row.categoryId
  dialogVisible.value = true
}

/**
 * 重置表单
 */
function resetForm() {
  form.id = undefined
  form.budgetType = 1
  form.budgetAmount = 0
  form.budgetYear = new Date().getFullYear().toString()
  form.budgetMonth = undefined
  form.categoryId = undefined
  formRef.value?.clearValidate()
}

/**
 * 提交表单
 */
async function handleSubmit() {
  if (!formRef.value) return
  
  // 年度预算时，不需要验证月份
  const rulesToValidate = form.budgetType === 1 
    ? rules 
    : { ...rules, budgetMonth: [] }
  
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    
    dialogLoading.value = true
    try {
      const submitData: FinanceBudgetDTO = {
        ...form,
        budgetYear: parseInt(form.budgetYear),
        budgetMonth: form.budgetMonth ? parseInt(form.budgetMonth.split('-')[1]) : undefined,
      }
      
      if (isEdit.value && form.id) {
        await updateBudget(form.id, submitData)
        ElMessage.success('更新成功')
      } else {
        await createBudget(submitData)
        ElMessage.success('创建成功')
      }
      
      dialogVisible.value = false
      loadBudgets()
    } catch (error: any) {
      ElMessage.error(error.message || '保存失败')
    } finally {
      dialogLoading.value = false
    }
  })
}

/**
 * 删除预算
 */
async function handleDelete(row: FinanceBudget) {
  try {
    await ElMessageBox.confirm(
      `确定要删除此预算吗？`,
      '提示',
      {
        type: 'warning',
      }
    )
    
    await deleteBudget(row.id)
    ElMessage.success('删除成功')
    loadBudgets()
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
  }
}

/**
 * 计算进度百分比
 */
function getProgress(budget: number, actual: number): number {
  if (!budget || budget === 0) return 0
  const percentage = (actual / budget) * 100
  return Math.min(percentage, 100)  // 最多显示 100%
}

/**
 * 获取进度条颜色
 * 
 * 为什么不同进度使用不同颜色？
 * - 绿色：未超预算（< 80%）
 * - 橙色：接近预算（80% - 100%）
 * - 红色：超预算（> 100%）
 */
function getProgressColor(budget: number, actual: number): string {
  const percentage = getProgress(budget, actual)
  if (percentage < 80) return '#67c23a'  // 绿色
  if (percentage <= 100) return '#e6a23c'  // 橙色
  return '#f56c6c'  // 红色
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

onMounted(async () => {
  await loadCategories()
  loadBudgets()
})
</script>

<style scoped>
.finance-budget-page { padding: 12px; }
.finance-budget-page :deep(.el-card){ border-radius:14px; border:1px solid #e5e7eb; }
.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 18px;
  gap: 16px;
  flex-wrap: wrap;
}
.page-header h2 {
  margin: 0;
  font-size: 22px;
  color: #0f172a;
}
.page-header p {
  margin: 6px 0 0;
  font-size: 14px;
  color: #94a3b8;
}
.page-actions {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}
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
.filter-bar {
  margin-top: 16px;
  padding: 14px 14px 0;
  border-radius: 12px;
  background: #f8fafc;
  border: 1px solid #e5e7eb;
}
.amount-text {
  font-weight: 600;
  color: #2563eb;
}
.progress-text {
  font-size: 12px;
  color: #64748b;
  margin-top: 4px;
}
.text-muted {
  color: #94a3b8;
}
</style>
