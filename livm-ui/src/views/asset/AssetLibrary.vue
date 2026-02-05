<template>
    <div class="asset-library-page">
      <el-card shadow="never">
        <template #header>
          <div class="page-header">
            <div class="title-area">
              <h2>个人资产库</h2>
              <span class="subtitle">统一管理你在系统中的文件资源</span>
            </div>
            <div class="header-actions">
              <el-upload
                :show-file-list="false"
                :http-request="handleCustomUpload"
              >
                <el-button type="primary">
                  <el-icon><Upload /></el-icon>
                  上传文件
                </el-button>
              </el-upload>
            </div>
          </div>
  
          <!-- 筛选栏 -->
          <div class="filter-bar">
            <el-form :inline="true" :model="query">
              <el-form-item label="文件类型">
                <el-select
                  v-model="query.fileType"
                  placeholder="全部类型"
                  clearable
                  style="width: 140px"
                >
                  <el-option
                    v-for="item in fileTypeOptions"
                    :key="item.value"
                    :label="item.label"
                    :value="item.value"
                  />
                </el-select>
              </el-form-item>
  
              <el-form-item label="关键字">
                <el-input
                  v-model="query.keyword"
                  placeholder="文件名关键字"
                  clearable
                  style="width: 200px"
                  @keyup.enter.native="handleSearch"
                />
              </el-form-item>
  
              <el-form-item label="上传时间">
                <el-date-picker
                  v-model="dateRange"
                  type="datetimerange"
                  range-separator="至"
                  start-placeholder="开始时间"
                  end-placeholder="结束时间"
                  format="YYYY-MM-DD HH:mm"
                  value-format="YYYY-MM-DD HH:mm:ss"
                  style="width: 340px"
                />
              </el-form-item>
  
              <el-form-item>
                <el-button type="primary" @click="handleSearch">查询</el-button>
                <el-button @click="handleReset">重置</el-button>
              </el-form-item>
            </el-form>
          </div>
        </template>
  
        <!-- 文件网格视图 -->
        <div v-loading="loading" class="asset-grid">
          <template v-if="items.length > 0">
            <div
              v-for="item in items"
              :key="item.id"
              class="asset-card"
            >
              <el-card shadow="hover" class="asset-card-inner">
                <div class="asset-thumb" @click="handlePreview(item)">
                  <img
                    v-if="isImage(item)"
                    :src="getThumbnailSrc(item)"
                    alt="thumb"
                    class="thumb-image"
                  />
                  <div v-else class="thumb-icon-wrapper">
                    <el-icon class="thumb-icon">
                      <component :is="getFileIcon(item)" />
                    </el-icon>
                  </div>
                </div>
  
                <div class="asset-info">
                  <el-tooltip :content="item.originalFilename" placement="top">
                    <div class="file-name">
                      {{ item.originalFilename }}
                    </div>
                  </el-tooltip>
                  <div class="file-meta">
                    <span class="file-size">{{ formatSize(item.fileSize) }}</span>
                    <span class="dot">·</span>
                    <span class="file-time">{{ formatTime(item.createTime) }}</span>
                  </div>
                </div>
  
                <div class="asset-actions">
                  <el-tooltip content="预览" placement="top">
                    <el-button
                      link
                      size="small"
                      @click="handlePreview(item)"
                    >
                      <el-icon><View /></el-icon>
                    </el-button>
                  </el-tooltip>
  
                  <el-tooltip content="复制链接" placement="top">
                    <el-button
                      link
                      size="small"
                      @click="handleCopyLink(item)"
                    >
                      <el-icon><Link /></el-icon>
                    </el-button>
                  </el-tooltip>
  
                  <el-tooltip content="删除" placement="top">
                    <el-button
                      link
                      type="danger"
                      size="small"
                      @click="handleDelete(item)"
                    >
                      <el-icon><Delete /></el-icon>
                    </el-button>
                  </el-tooltip>
                </div>
              </el-card>
            </div>
          </template>
  
          <el-empty
            v-else
            description="暂无文件，可以点击右上角“上传文件”"
          />
        </div>
  
        <!-- 分页 -->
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
  
      <!-- 图片预览弹窗 -->
      <el-dialog
        v-model="previewDialogVisible"
        width="60%"
        top="5vh"
        :title="previewItem?.originalFilename || '文件预览'"
      >
        <div class="preview-body" v-if="previewItem">
          <template v-if="isImage(previewItem)">
            <img
              :src="getAccessSrc(previewItem)"
              alt="preview"
              class="preview-image"
            />
          </template>
          <template v-else>
            <p>暂不支持预览该类型文件，可以通过下方按钮下载或复制链接。</p>
            <el-descriptions :column="1" border>
              <el-descriptions-item label="文件名">
                {{ previewItem.originalFilename }}
              </el-descriptions-item>
              <el-descriptions-item label="大小">
                {{ formatSize(previewItem.fileSize) }}
              </el-descriptions-item>
              <el-descriptions-item label="类型">
                {{ previewItem.mimeType }} ({{ previewItem.fileType }})
              </el-descriptions-item>
              <el-descriptions-item label="上传时间">
                {{ formatTime(previewItem.createTime) }}
              </el-descriptions-item>
            </el-descriptions>
          </template>
        </div>
  
        <template #footer>
          <el-button @click="previewDialogVisible = false">关 闭</el-button>
          <el-button type="primary" v-if="previewItem" @click="handleCopyLink(previewItem)">
            复制链接
          </el-button>
        </template>
      </el-dialog>
    </div>
  </template>
  
  <script setup lang="ts">
import { ref, reactive, onMounted, watch } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { UploadRequestOptions } from 'element-plus'
import {
  Upload,
  View,
  Delete,
  Link,
  Document,
  VideoCamera,
  Files,
} from '@element-plus/icons-vue'
  import type { AssetFileItem, AssetListQuery } from '@/api/asset'
  import {
    listAssetFiles,
    uploadAssetFile,
    deleteAssetFile,
    getAssetAccessUrl,
    getAssetThumbnailUrl,
  } from '@/api/asset'
  
  // ========== 状态 ==========
  
  const loading = ref(false)
  const items = ref<AssetFileItem[]>([])
  const pageNum = ref(1)
  const pageSize = ref(20)
  const total = ref(0)
  
  const query = reactive<AssetListQuery>({
    fileType: undefined,
    keyword: '',
    startTime: undefined,
    endTime: undefined,
  })
  
  // 时间范围，用于日期选择器（字符串数组）
  const dateRange = ref<[string, string] | null>(null)
  
  // 预览相关
  const previewDialogVisible = ref(false)
  const previewItem = ref<AssetFileItem | null>(null)
  
  // 文件类型选项（可以根据项目实际 FileType 枚举调整）
  const fileTypeOptions = [
    { label: '全部类型', value: '' },
    { label: '图片', value: 'IMAGE' },
    { label: '文档', value: 'DOC' },
    { label: '视频', value: 'VIDEO' },
    { label: '其他', value: 'OTHER' },
  ]
  
  // ========== 监听 ==========
  
  watch(dateRange, (val) => {
    if (val && val.length === 2) {
      query.startTime = val[0]
      query.endTime = val[1]
    } else {
      query.startTime = undefined
      query.endTime = undefined
    }
  })
  
  // ========== 方法 ==========
  
  async function loadData() {
    loading.value = true
    try {
      const res = await listAssetFiles({
        pageNum: pageNum.value,
        pageSize: pageSize.value,
        fileType: query.fileType || undefined,
        keyword: query.keyword?.trim() || undefined,
        startTime: query.startTime,
        endTime: query.endTime,
      })
      items.value = res.records || []
      total.value = res.total || 0
    } catch (error: any) {
      ElMessage.error(error.message || '加载文件列表失败')
      items.value = []
      total.value = 0
    } finally {
      loading.value = false
    }
  }
  
  function handleSearch() {
    pageNum.value = 1
    loadData()
  }
  
  function handleReset() {
    query.fileType = undefined
    query.keyword = ''
    query.startTime = undefined
    query.endTime = undefined
    dateRange.value = null
    pageNum.value = 1
    loadData()
  }
  
  function handlePageChange(page: number) {
    pageNum.value = page
    loadData()
  }
  
  // 自定义上传逻辑：复用 uploadAssetFile API
  async function handleCustomUpload(options: UploadRequestOptions) {
    const { file } = options
    try {
      await uploadAssetFile(file as File)
      ElMessage.success('上传成功')
      // 上传后自动刷新当前页（可以根据需要重置到第一页）
      pageNum.value = 1
      loadData()
    } catch (error: any) {
      ElMessage.error(error.message || '上传失败')
    }
  }
  
  // 判断是否为图片类型
  function isImage(item: AssetFileItem): boolean {
    return item.fileType === 'IMAGE' || item.mimeType.startsWith('image/')
  }
  
  // 获取缩略图地址
  function getThumbnailSrc(item: AssetFileItem): string {
    // 优先使用后端返回的 thumbnailUrl，如果为空则使用缩略图接口
    if (item.thumbnailUrl) {
      return item.thumbnailUrl
    }
    return getAssetThumbnailUrl(item.id)
  }
  
  // 获取原图/预览地址
  function getAccessSrc(item: AssetFileItem): string {
    if (item.url) {
      // 如果后端 url 已经是 /api/files/... 可以直接用
      return item.url
    }
    return getAssetAccessUrl(item.id)
  }
  
  // 显示预览弹窗
  function handlePreview(item: AssetFileItem) {
    previewItem.value = item
    previewDialogVisible.value = true
  }
  
  // 删除文件
  async function handleDelete(item: AssetFileItem) {
    try {
      await ElMessageBox.confirm(
        `确定要删除文件「${item.originalFilename}」吗？`,
        '提示',
        { type: 'warning' },
      )
      await deleteAssetFile(item.id)
      ElMessage.success('删除成功')
      // 如果当前页删到空，可以考虑自动回退一页，这里简化为重新加载当前页
      loadData()
    } catch (error: any) {
      if (error !== 'cancel') {
        ElMessage.error(error.message || '删除失败')
      }
    }
  }
  
  // 复制文件访问链接到剪贴板
  async function handleCopyLink(item: AssetFileItem) {
    const url = getAccessSrc(item)
    try {
      await navigator.clipboard.writeText(url)
      ElMessage.success('链接已复制到剪贴板')
    } catch {
      ElMessage.error('复制失败，请手动复制')
    }
  }
  
  // 选择文件图标（非图片）
  function getFileIcon(item: AssetFileItem) {
    if (item.fileType === 'DOC' || item.mimeType.includes('pdf')) {
      return Document
    }
    if (item.fileType === 'VIDEO' || item.mimeType.startsWith('video/')) {
      return VideoCamera
    }
    // 兜底：通用文件图标
    return Files
  }
  
  // 格式化文件大小
  function formatSize(size: number): string {
    if (!size || size <= 0) return '0 B'
    const kb = size / 1024
    if (kb < 1024) return `${kb.toFixed(1)} KB`
    const mb = kb / 1024
    if (mb < 1024) return `${mb.toFixed(1)} MB`
    const gb = mb / 1024
    return `${gb.toFixed(1)} GB`
  }
  
  // 格式化时间
  function formatTime(time: string): string {
    if (!time) return ''
    const date = new Date(time)
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    const hour = String(date.getHours()).padStart(2, '0')
    const minute = String(date.getMinutes()).padStart(2, '0')
    return `${year}-${month}-${day} ${hour}:${minute}`
  }
  
  // ========== 生命周期 ==========
  
  onMounted(() => {
    loadData()
  })
  </script>
  
  <style scoped>
  .asset-library-page {
    padding: 20px;
  }
  
  .page-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 12px;
  }
  
  .title-area h2 {
    margin: 0;
    font-size: 20px;
    color: #303133;
  }
  
  .subtitle {
    font-size: 12px;
    color: #909399;
  }
  
  .filter-bar {
    margin-top: 16px;
  }
  
  .asset-grid {
    margin-top: 16px;
    min-height: 200px;
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
    gap: 16px;
  }
  
  .asset-card {
    width: 100%;
  }
  
  .asset-card-inner {
    display: flex;
    flex-direction: column;
    height: 100%;
  }
  
  .asset-thumb {
    width: 100%;
    height: 140px;
    border-radius: 4px;
    overflow: hidden;
    background: #f5f7fa;
    display: flex;
    align-items: center;
    justify-content: center;
    cursor: pointer;
  }
  
  .thumb-image {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  
  .thumb-icon-wrapper {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 100%;
    height: 100%;
  }
  
  .thumb-icon {
    font-size: 40px;
    color: #909399;
  }
  
  .asset-info {
    margin-top: 8px;
  }
  
  .file-name {
    font-size: 14px;
    font-weight: 500;
    color: #303133;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  
  .file-meta {
    margin-top: 4px;
    font-size: 12px;
    color: #909399;
  }
  
  .file-size {
    font-weight: 500;
  }
  
  .dot {
    margin: 0 4px;
  }
  
  .asset-actions {
    display: flex;
    justify-content: flex-end;
    margin-top: 8px;
  }
  
  .pagination-bar {
    margin-top: 16px;
    display: flex;
    justify-content: flex-end;
  }
  
  .preview-body {
    text-align: center;
  }
  
  .preview-image {
    max-width: 100%;
    max-height: 70vh;
    border-radius: 4px;
    box-shadow: 0 2px 12px rgba(0, 0, 0, 0.2);
  }
  </style>