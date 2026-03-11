<template>
    <div class="asset-library-page">
      <div class="asset-panel">
        <div class="page-header">
            <div class="title-area">
              <h2>文件库</h2>
              <span class="subtitle">统一管理你在系统中的文件资源</span>
            </div>
            <div class="header-actions">
              <el-upload
                ref="uploadRef"
                :show-file-list="false"
                :http-request="handleCustomUpload"
                :on-progress="handleUploadProgress"
                :on-success="handleUploadSuccess"
                :on-error="handleUploadError"
                :on-change="handleUploadChange"
                :auto-upload="false"
                multiple
                :limit="10"
              >
                <el-button type="primary" class="upload-button">
                  <el-icon><upload-filled /></el-icon>
                  上传文件
                </el-button>
              </el-upload>
              <div class="upload-tip">支持多文件上传，单个文件不超过100MB</div>
            </div>
            
            <!-- 上传进度列表 -->
            <div v-if="uploadingFiles.length > 0" class="upload-progress-list">
              <div
                v-for="file in uploadingFiles"
                :key="file.uid"
                class="upload-progress-item"
              >
                <div class="file-info">
                  <span class="file-name">{{ file.name }}</span>
                  <span class="file-size">{{ formatSize(file.size) }}</span>
                </div>
                <el-progress
                  :percentage="file.percentage || 0"
                  :status="file.status === 'error' ? 'exception' : undefined"
                  :stroke-width="6"
                />
                <div class="file-actions">
                  <el-button
                    v-if="file.status === 'error'"
                    type="primary"
                    link
                    size="small"
                    @click="retryUpload(file)"
                  >
                    重试
                  </el-button>
                  <el-button
                    type="danger"
                    link
                    size="small"
                    @click="cancelUpload(file)"
                  >
                    取消
                  </el-button>
                </div>
              </div>
            </div>
          </div>
  
          <!-- 筛选栏 -->
          <div class="filter-bar">
            <el-form :inline="true" :model="query">
              <el-form-item label="业务模块">
                <el-select
                  v-model="query.bizModule"
                  placeholder="全部模块"
                  clearable
                  style="width: 140px"
                >
                  <el-option
                    v-for="item in bizModuleOptions"
                    :key="item.value"
                    :label="item.label"
                    :value="item.value"
                  />
                </el-select>
              </el-form-item>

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
                  placeholder="文件名关键字（输入后自动搜索）"
                  clearable
                  style="width: 200px"
                  @keyup.enter.native="handleSearch"
                >
                  <template #prefix>
                    <el-icon v-if="searching" class="is-loading"><Loading /></el-icon>
                  </template>
                </el-input>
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
  
        <!-- 文件网格视图 -->
        <div v-loading="loading" class="asset-grid">
          <template v-if="items.length > 0">
            <div
              v-for="item in items"
              :key="item.id"
              class="asset-card"
            >
              <div class="asset-card-inner" :class="{ 'is-image': isImage(item) }">
                <div class="asset-thumb" @click="handlePreview(item)">
                  <img
                    v-if="isImage(item)"
                    :src="getThumbnailSrc(item)"
                    alt="thumb"
                    class="thumb-image"
                    @error="(e) => handleThumbError(e, item)"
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
                </div>

                <div class="asset-meta">
                  <div class="file-meta">
                    <span class="file-size">{{ formatSize(item.fileSize) }}</span>
                    <span class="dot">·</span>
                    <span class="file-time">{{ formatTime(item.createTime) }}</span>
                  </div>
                  <div class="file-biz-module" v-if="item.bizModule">
                    <el-tag
                      :type="getBizModuleTagType(item.bizModule)"
                      size="small"
                      effect="plain"
                    >
                      {{ getBizModuleLabel(item.bizModule) }}
                    </el-tag>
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
              </div>
            </div>
          </template>
  
          <EmptyState
            v-else
            type="asset"
            @action="handleUploadClick"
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
      </div>
  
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
              <el-descriptions-item label="业务模块" v-if="previewItem.bizModule">
                <el-tag
                  :type="getBizModuleTagType(previewItem.bizModule)"
                  size="small"
                  effect="plain"
                >
                  {{ getBizModuleLabel(previewItem.bizModule) }}
                </el-tag>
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
  UploadFilled,
  View,
  Delete,
  Link,
  Document,
  VideoCamera,
  Files,
  Loading,
} from '@element-plus/icons-vue'
  import type { AssetFileItem, AssetListQuery } from '@/api/asset'
  import {
    listAssetFiles,
    uploadAssetFile,
    deleteAssetFile,
    getAssetAccessUrl,
    getAssetThumbnailUrl,
  } from '@/api/asset'
  import { debounce } from '@/utils/debounce'
  import EmptyState from '@/components/EmptyState.vue'
  
  // ========== 状态 ==========
  
  const loading = ref(false)
  const searching = ref(false) // 搜索状态
  const items = ref<AssetFileItem[]>([])
  const pageNum = ref(1)
  const pageSize = ref(20)
  const total = ref(0)
  
const query = reactive<AssetListQuery>({
  fileType: undefined,
  keyword: '',
  bizModule: undefined, // 默认显示所有模块，用户可以通过筛选器选择
  startTime: undefined,
  endTime: undefined,
})
  
  // 时间范围，用于日期选择器（字符串数组）
  const dateRange = ref<[string, string] | null>(null)
  
  // 预览相关
  const previewDialogVisible = ref(false)
  const previewItem = ref<AssetFileItem | null>(null)
  
  // 上传相关
  const uploadRef = ref()

  // 触发上传
  function handleUploadClick() {
    const uploadComponent = uploadRef.value
    if (uploadComponent) {
      // 触发文件选择
      const input = uploadComponent.$el?.querySelector('input[type="file"]')
      if (input) {
        input.click()
      }
    }
  }
  interface UploadFile {
    uid: number | string
    name: string
    size: number
    percentage: number
    status: 'uploading' | 'success' | 'error'
  }
  const uploadingFiles = ref<UploadFile[]>([])
  
  // 更新上传文件状态
  function updateUploadFileStatus(uid: number | string, updates: Partial<UploadFile>) {
    const file = uploadingFiles.value.find((f) => f.uid === uid)
    if (file) {
      Object.assign(file, updates)
    }
  }
  
  // 文件类型选项（可以根据项目实际 FileType 枚举调整）
  const fileTypeOptions = [
    { label: '全部类型', value: '' },
    { label: '图片', value: 'IMAGE' },
    { label: '文档', value: 'DOCUMENT' },
    { label: '视频', value: 'VIDEO' },
    { label: '其他', value: 'OTHER' },
  ]

  // 业务模块选项
  const bizModuleOptions = [
    { label: '全部模块', value: '' },
    { label: '个人资产库', value: 'ASSET_LIB' },
    { label: '知识库笔记', value: 'KB_NOTE' },
    { label: '任务', value: 'TASK' },
    { label: '财务', value: 'FINANCE' },
    { label: '大模型知识库', value: 'AI_KNOWLEDGE' },
    { label: '其他', value: 'OTHER' },
  ]

  // 业务模块标签映射
  const bizModuleLabelMap: Record<string, string> = {
    ASSET_LIB: '个人资产库',
    KB_NOTE: '知识库笔记',
    TASK: '任务',
    FINANCE: '财务',
    AI_KNOWLEDGE: '大模型知识库',
    OTHER: '其他',
  }

  // 获取业务模块标签
  function getBizModuleLabel(bizModule: string): string {
    return bizModuleLabelMap[bizModule] || bizModule
  }

  // 获取业务模块标签类型（用于 el-tag 的 type 属性）
  function getBizModuleTagType(bizModule: string): string {
    const typeMap: Record<string, string> = {
      ASSET_LIB: 'primary',
      KB_NOTE: 'success',
      TASK: 'warning',
      FINANCE: 'danger',
      AI_KNOWLEDGE: 'info',
      OTHER: '',
    }
    return typeMap[bizModule] || ''
  }
  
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

  // 搜索防抖处理
  const debouncedSearch = debounce(() => {
    handleSearch()
  }, 400)

  // 监听关键字变化，自动搜索（防抖）
  watch(
    () => query.keyword,
    (newVal, oldVal) => {
      // 如果关键字被清空，立即搜索
      if (!newVal && oldVal) {
        handleSearch()
        return
      }
      // 如果关键字有值，使用防抖搜索
      if (newVal && newVal.trim()) {
        searching.value = true
        debouncedSearch()
      }
    }
  )
  
  // ========== 方法 ==========
  
  async function loadData() {
    loading.value = true
    searching.value = false
    try {
      const res = await listAssetFiles({
        pageNum: pageNum.value,
        pageSize: pageSize.value,
        fileType: query.fileType || undefined,
        keyword: query.keyword?.trim() || undefined,
        bizModule: query.bizModule || undefined, // 传递业务模块过滤参数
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
      searching.value = false
    }
  }
  
  function handleSearch() {
    pageNum.value = 1
    loadData()
  }
  
  function handleReset() {
    query.fileType = undefined
    query.keyword = ''
    query.bizModule = undefined // 重置为全部模块（不限制）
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
    const { file, onProgress, onSuccess, onError } = options
    
    // 添加到上传列表
    const uploadFile = {
      uid: file.uid,
      name: file.name,
      size: file.size,
      percentage: 0,
      status: 'uploading' as const,
    }
    uploadingFiles.value.push(uploadFile)
    
    try {
      // 创建FormData
      const formData = new FormData()
      formData.append('file', file as File)
      
      // 使用axios直接上传，支持进度
      const axios = (await import('axios')).default
      const { useUserStore } = await import('@/stores/user')
      const userStore = useUserStore()
      const token = userStore.token
      
      await axios.post('/api/front/files/upload', formData, {
        headers: {
          'Content-Type': 'multipart/form-data',
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
        },
        onUploadProgress: (progressEvent: any) => {
          if (progressEvent.total) {
            const percent = Math.round((progressEvent.loaded * 100) / progressEvent.total)
            updateUploadFileStatus(file.uid, { percentage: percent })
            if (onProgress) {
              onProgress({
                percent,
                loaded: progressEvent.loaded,
                total: progressEvent.total,
              } as any)
            }
          }
        },
      })
      
      updateUploadFileStatus(file.uid, { status: 'success', percentage: 100 })
      ElMessage.success(`${file.name} 上传成功`)
      
      if (onSuccess) {
        onSuccess({} as any, file as any)
      }
      
      // 延迟移除，让用户看到成功状态
      setTimeout(() => {
        const index = uploadingFiles.value.findIndex((f) => f.uid === file.uid)
        if (index > -1) {
          uploadingFiles.value.splice(index, 1)
        }
      }, 2000)
      
      // 刷新列表
      pageNum.value = 1
      loadData()
    } catch (error: any) {
      updateUploadFileStatus(file.uid, { status: 'error' })
      const errorMsg = error.response?.data?.message || error.message || '上传失败'
      ElMessage.error(`${file.name} 上传失败：${errorMsg}`)
      if (onError) {
        onError(error, file as any)
      }
    }
  }
  
  // 上传进度回调
  function handleUploadProgress(_event: any, _file: any) {
    // 进度已在handleCustomUpload中处理
  }
  
  // 上传成功回调
  function handleUploadSuccess(_response: any, _file: any) {
    // 成功消息已在handleCustomUpload中处理
  }
  
  // 上传失败回调
  function handleUploadError(error: any, _file: any) {
    // 错误消息已在handleCustomUpload中处理
    console.error('上传失败', error)
  }

  // 选择文件后自动触发上传（auto-upload=false 时需要手动触发）
  function handleUploadChange(_file: any, fileList: any[]) {
    const uploadComponent = uploadRef.value
    if (!uploadComponent) return
    // 触发本次选择的所有文件上传
    fileList.forEach((item) => {
      if (item?.status === 'ready') {
        uploadComponent.submit(item)
      }
    })
  }
  
  // 重试上传
  async function retryUpload(file: any) {
    const index = uploadingFiles.value.findIndex((f) => f.uid === file.uid)
    if (index > -1) {
      uploadingFiles.value.splice(index, 1)
    }
    
    // 重新触发上传
    const uploadComponent = uploadRef.value
    if (uploadComponent) {
      // 需要重新选择文件，这里简化处理
      ElMessage.info('请重新选择文件上传')
    }
  }
  
  // 取消上传
  function cancelUpload(file: any) {
    const index = uploadingFiles.value.findIndex((f) => f.uid === file.uid)
    if (index > -1) {
      uploadingFiles.value.splice(index, 1)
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

  // 缩略图加载失败时回退到原图
  function handleThumbError(event: Event, item: AssetFileItem) {
    const target = event.target as HTMLImageElement | null
    if (!target) return
    const fallback = getAccessSrc(item)
    if (target.src !== fallback) {
      target.src = fallback
    }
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
  
  .asset-panel {
    background: #fff;
    border: 2px solid #e4e7ed;
    border-radius: 16px;
    padding: 16px;
  }

  .page-header {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    gap: 16px;
    margin-bottom: 12px;
  }

  .header-actions {
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: 6px;
  }

  .upload-button {
    border-radius: 999px;
    padding: 0 20px;
  }

  .upload-tip {
    font-size: 12px;
    color: #909399;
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

  .filter-bar :deep(.el-input__wrapper),
  .filter-bar :deep(.el-select__wrapper),
  .filter-bar :deep(.el-date-editor) {
    border-radius: 999px;
  }

  .filter-bar :deep(.el-button) {
    border-radius: 999px;
    padding: 0 18px;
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
    position: relative;
    display: flex;
    flex-direction: column;
    height: 100%;
    border: 2px solid #e4e7ed;
    border-radius: 12px;
    padding: 10px;
    background: #fff;
    transition: border-color 0.2s ease, box-shadow 0.2s ease;
  }

  .asset-card-inner:hover {
    border-color: #c6d2ff;
    box-shadow: 0 6px 16px rgba(15, 23, 42, 0.08);
  }

  .asset-card-inner .asset-meta,
  .asset-card-inner .asset-actions {
    opacity: 0;
    pointer-events: none;
    transform: translateY(6px);
    transition: opacity 0.2s ease, transform 0.2s ease;
  }

  .asset-card-inner:hover .asset-meta,
  .asset-card-inner:hover .asset-actions {
    opacity: 1;
    pointer-events: auto;
    transform: translateY(0);
  }
  
  .asset-thumb {
    width: 100%;
    height: 140px;
    border-radius: 10px;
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
    margin-top: 10px;
    padding-bottom: 4px;
  }

  .asset-meta {
    position: absolute;
    left: 12px;
    right: 12px;
    bottom: 12px;
    padding: 8px 10px;
    border-radius: 10px;
    background: rgba(255, 255, 255, 0.96);
    box-shadow: 0 8px 20px rgba(15, 23, 42, 0.12);
  }
  
  .file-name {
    font-size: 14px;
    font-weight: 400;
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

.file-biz-module {
  margin-top: 6px;
}
  
  .asset-actions {
    position: absolute;
    right: 12px;
    bottom: 14px;
    display: flex;
    justify-content: flex-end;
    gap: 8px;
    padding: 6px 10px;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.96);
    box-shadow: 0 8px 20px rgba(15, 23, 42, 0.12);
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

  .upload-progress-list {
    margin-top: 16px;
    padding: 12px;
    background: #f5f7fa;
    border-radius: 8px;
  }

  .upload-progress-item {
    margin-bottom: 12px;
    padding: 12px;
    background: #fff;
    border-radius: 4px;
    border: 1px solid #e4e7ed;
  }

  .upload-progress-item:last-child {
    margin-bottom: 0;
  }

  .file-info {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 8px;
  }

  .file-name {
    font-size: 14px;
    color: #303133;
    flex: 1;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    margin-right: 12px;
  }

  .file-size {
    font-size: 12px;
    color: #909399;
  }

  .file-actions {
    margin-top: 8px;
    display: flex;
    justify-content: flex-end;
    gap: 8px;
  }
  </style>