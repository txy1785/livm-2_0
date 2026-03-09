<template>
  <div class="page-shell">
    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="page-header">
          <h2 class="page-title">操作日志</h2>
        </div>

        <div class="filter-card">
          <el-form :inline="true" :model="query">
            <el-form-item label="操作模块">
              <el-select v-model="query.module" placeholder="全部" clearable style="width: 140px">
                <el-option label="任务管理" value="任务管理" />
                <el-option label="日程管理" value="日程管理" />
                <el-option label="财务管理" value="财务管理" />
                <el-option label="健康追踪" value="健康追踪" />
                <el-option label="知识库" value="知识库" />
              </el-select>
            </el-form-item>

            <el-form-item label="操作类型">
              <el-select v-model="query.type" placeholder="全部" clearable style="width: 140px">
                <el-option label="登录" :value="1" />
                <el-option label="登出" :value="2" />
                <el-option label="新增" :value="3" />
                <el-option label="修改" :value="4" />
                <el-option label="删除" :value="5" />
                <el-option label="查询" :value="6" />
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

      <el-table v-loading="loading" :data="tableData" border class="table-modern">
        <el-table-column prop="createTime" label="操作时间" width="180">
          <template #default="{ row }">{{ formatDateTime(row.createTime) }}</template>
        </el-table-column>
        <el-table-column prop="username" label="用户名" width="120" />
        <el-table-column prop="operationModule" label="操作模块" width="120" />
        <el-table-column prop="operationType" label="操作类型" width="100">
          <template #default="{ row }">
            <el-tag :type="getOperationTypeTagType(row.operationType)" size="small">{{ getOperationTypeName(row.operationType) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="operationContent" label="操作内容" min-width="200" show-overflow-tooltip />
        <el-table-column prop="requestMethod" label="请求方法" width="100">
          <template #default="{ row }">
            <el-tag :type="getMethodTagType(row.requestMethod)" size="small">{{ row.requestMethod }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="clientIp" label="IP地址" width="140" />
        <el-table-column prop="operationResult" label="操作结果" width="100">
          <template #default="{ row }">
            <el-tag :type="row.operationResult === 1 ? 'success' : 'danger'" size="small">
              {{ row.operationResult === 1 ? '成功' : '失败' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="duration" label="耗时(ms)" width="100">
          <template #default="{ row }">{{ row.duration || '-' }}</template>
        </el-table-column>
      </el-table>

      <div class="pagination-bar" v-if="total > 0">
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
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, watch } from 'vue'
import { ElMessage } from 'element-plus'
import type { OperationLog } from '@/api/operationLog'
import { pageOperationLogs } from '@/api/operationLog'

const loading = ref(false)
const tableData = ref<OperationLog[]>([])
const pageNum = ref(1)
const pageSize = ref(10)
const total = ref(0)

const query = reactive({
  module: undefined as string | undefined,
  type: undefined as number | undefined,
  startDate: undefined as string | undefined,
  endDate: undefined as string | undefined,
})

const dateRange = ref<[string, string] | null>(null)

watch(dateRange, (val) => {
  if (val) {
    query.startDate = val[0]
    query.endDate = val[1]
  } else {
    query.startDate = undefined
    query.endDate = undefined
  }
})

async function loadData() {
  loading.value = true
  try {
    const res: any = await pageOperationLogs(
      pageNum.value,
      pageSize.value,
      undefined,
      query.module,
      query.type,
      query.startDate,
      query.endDate,
    )
    tableData.value = res?.records || []
    total.value = res?.total || 0
  } catch (error: any) {
    ElMessage.error(error.message || '加载操作日志失败')
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  pageNum.value = 1
  loadData()
}

function handleReset() {
  query.module = undefined
  query.type = undefined
  dateRange.value = null
  pageNum.value = 1
  loadData()
}

function handlePageChange(page: number) {
  pageNum.value = page
  loadData()
}

function getOperationTypeName(type: number): string {
  const typeMap: Record<number, string> = {
    1: '登录',
    2: '登出',
    3: '新增',
    4: '修改',
    5: '删除',
    6: '查询',
  }
  return typeMap[type] || '未知'
}

function getOperationTypeTagType(type: number): string {
  const typeMap: Record<number, string> = {
    1: 'success',
    2: 'info',
    3: 'primary',
    4: 'warning',
    5: 'danger',
    6: '',
  }
  return typeMap[type] || ''
}

function getMethodTagType(method: string): string {
  const methodMap: Record<string, string> = {
    GET: '',
    POST: 'success',
    PUT: 'warning',
    DELETE: 'danger',
  }
  return methodMap[method] || ''
}

function formatDateTime(dateTime: string): string {
  if (!dateTime) return ''
  const date = new Date(dateTime)
  return date.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit',
  })
}

onMounted(() => {
  loadData()
})
</script>

<style scoped>
.page-shell { padding: 4px; }
.panel-card { border-radius: 14px; border: 1px solid #e5e7eb; }
.page-title { margin: 0; font-size: 22px; color: #0f172a; }
.filter-card { margin-top: 16px; padding: 14px 14px 0; border-radius: 12px; background: #f8fafc; border: 1px solid #e5e7eb; }
.table-modern { border-radius: 12px; overflow: hidden; }
.pagination-bar { margin-top: 20px; display: flex; justify-content: flex-end; }
</style>
