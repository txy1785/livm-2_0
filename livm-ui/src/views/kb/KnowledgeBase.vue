<template>
  <div class="kb-page">
    <div class="kb-layout">
      <section class="kb-right">
        <div class="kb-header">
          <div>
            <h1 class="kb-page-title">笔记记录</h1>
            <p class="kb-page-desc">快速记录想法和备忘</p>
          </div>
          <el-button class="kb-primary-btn" type="primary" @click="handleCreateNote">
            新建笔记
          </el-button>
        </div>

        <div class="kb-section-header">
          <div class="kb-section-title">目录与笔记</div>
          <div class="kb-section-subtitle">
            子目录 {{ childFolders.length }} · 笔记 {{ displayedNotes.length }}
          </div>
        </div>

        <div class="kb-path-tabs">
          <button
            class="kb-path-tab"
            :class="{ 'is-active': currentFolderId === null }"
            @click="handleFolderClick(0)"
          >
            全部目录
          </button>
          <template v-for="item in folderPath" :key="item.id">
            <span class="kb-path-sep">/</span>
            <button
              class="kb-path-tab"
              :class="{ 'is-active': item.id === currentFolderId }"
              @click="handlePathClick(item.id)"
            >
              {{ item.name }}
            </button>
          </template>
        </div>

        <div class="kb-search">
          <el-input
            v-model="searchKeyword"
            placeholder="搜索笔记..."
            clearable
            @input="handleSearch"
            @clear="handleSearchClear"
            @keyup.enter="handleSearch"
          >
            <template #prefix>
              <el-icon><Search /></el-icon>
            </template>
          </el-input>
        </div>

        <div v-loading="noteLoading" class="kb-notes">
          <div
            v-if="(isSearchMode ? displayedNotes.length === 0 : childFolders.length === 0 && displayedNotes.length === 0)"
            class="kb-empty-card"
          >
            {{ searchKeyword ? '没有找到匹配的笔记' : '还没有任何内容' }}
          </div>
          <div v-else class="kb-notes-grid">
            <div
              v-if="!isSearchMode"
              v-for="folder in childFolders"
              :key="`folder-${folder.id}`"
              class="kb-folder-card"
              @click="handleFolderClick(folder.id)"
            >
              <div class="kb-folder-card-icon">
                <el-icon><Folder /></el-icon>
              </div>
              <div class="kb-folder-card-body">
                <div class="kb-folder-card-title" :title="folder.name">
                  {{ folder.name }}
                </div>
                <div class="kb-folder-card-meta">目录</div>
              </div>
              <el-icon class="kb-folder-card-arrow"><ArrowRight /></el-icon>
            </div>

            <div
              v-for="note in displayedNotes"
              :key="note.id"
              class="kb-note-card"
              @click="selectNote(note)"
            >
              <div class="kb-note-header">
                <h3 class="kb-note-title" v-html="highlightText(note.title, searchKeyword)"></h3>
                <div class="kb-note-actions">
                  <el-button
                    class="kb-icon-btn"
                    text
                    @click.stop="handleDownloadNote(note.id, note.title)"
                  >
                    <el-icon><Download /></el-icon>
                  </el-button>
                  <el-button
                    class="kb-icon-btn"
                    text
                    @click.stop="handleDeleteNote(note.id)"
                  >
                    <el-icon><Delete /></el-icon>
                  </el-button>
                </div>
              </div>
              <p class="kb-note-content">
                {{ getNotePreview(note) }}
              </p>
              <div class="kb-note-footer">
                <span class="kb-note-time">{{ formatRelativeTime(note.updateTime || note.updatedAt || note.updated_at) }}</span>
              </div>
            </div>
          </div>
        </div>

        <el-card v-if="editorVisible" class="kb-card kb-editor" shadow="never">
          <template #header>
            <div class="kb-card-header" style="align-items:flex-start;">
              <el-input
                v-model="form.title"
                placeholder="笔记标题"
                style="max-width: 420px"
              />
              <div class="kb-editor-actions">
                <el-button :type="!previewVisible ? 'primary' : 'default'" size="small" @click="previewVisible = false">编辑</el-button>
                <el-button :type="previewVisible ? 'primary' : 'default'" size="small" @click="previewVisible = true">预览</el-button>
                <el-button
                  v-if="form.id"
                  type="success"
                  size="small"
                  @click="handleDownloadNote(form.id, form.title)"
                >
                  下载
                </el-button>
                <el-button
                  type="primary"
                  @click="saveNote"
                  :loading="saveLoading"
                >
                  保存 (Ctrl+S)
                </el-button>
              </div>
            </div>
          </template>

          <div v-if="!previewVisible" class="upload-toolbar">
            <el-upload
              ref="uploadRef"
              :auto-upload="false"
              :on-change="handleFileChange"
              :show-file-list="false"
              accept="image/*"
              multiple
            >
              <template #trigger>
                <el-button type="primary" :icon="Upload" size="small">
                  上传图片
                </el-button>
              </template>
            </el-upload>
            <span class="upload-tip">支持拖拽图片到编辑器，或点击按钮选择图片</span>
          </div>

          <div
            v-if="!previewVisible"
            class="markdown-editor-wrapper"
            ref="editorWrapperRef"
          >
            <v-md-editor
              v-model="form.content"
              height="520px"
              @upload-image="handleUploadImage"
            />
            <div v-if="uploading" class="upload-overlay">
              <el-icon class="is-loading"><Loading /></el-icon>
              <span>上传中...</span>
            </div>
          </div>
          <div v-else class="kb-preview">
            <v-md-editor v-model="form.content" height="520px" mode="preview" />
          </div>
        </el-card>
      </section>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onBeforeUnmount, nextTick } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Search, Loading, Upload, Download, Delete, ArrowRight, Folder } from '@element-plus/icons-vue'
import {
  listNotes,
  getNote,
  createNote,
  updateNote,
  deleteNote,
  downloadNote,
  searchNotes,
} from '@/api/kb/note'
import { getChildren, getFolder } from '@/api/kb/folder'
import { uploadFileWithModule } from '@/api/file'

const route = useRoute()

const currentFolderId = ref<number | null>(null)
const noteList = ref<any[]>([])

const allNotes = ref<any[]>([]) // 存储所有笔记用于搜索
const noteLoading = ref(false)
const currentNote = ref<any>(null)
const saveLoading = ref(false)
const editorVisible = ref(false)
const childFolders = ref<any[]>([])
const searchKeyword = ref('')
const isSearchMode = ref(false)

const displayedNotes = computed(() => (isSearchMode.value ? filteredNoteList.value : noteList.value))
const folderPath = computed(() => buildFolderPath(currentFolderId.value))

const form = ref({
  id: null as number | null,
  title: '',
  content: '',
  folderId: null as number | null,
})
const previewVisible = ref(false)
const uploading = ref(false)
const uploadRef = ref()
const editorWrapperRef = ref<HTMLElement | null>(null)
const folderIndex = ref(new Map<number, { id: number; parentId: number | null; name: string }>())

function updateFolderIndex(folders: any[]) {
  folders.forEach((folder) => {
    if (!folder || folder.id === undefined || folder.id === null) return
    const parentId = folder.parentId ?? null
    folderIndex.value.set(Number(folder.id), {
      id: Number(folder.id),
      parentId: parentId !== null ? Number(parentId) : null,
      name: folder.name || '',
    })
  })
}

function buildFolderPath(folderId: number | null) {
  if (!folderId) return []
  const path: { id: number; name: string }[] = []
  let currentId: number | null = folderId
  const guard = new Set<number>()
  while (currentId !== null && folderIndex.value.has(currentId)) {
    if (guard.has(currentId)) break
    guard.add(currentId)
    const node = folderIndex.value.get(currentId)
    if (!node) break
    path.unshift({ id: node.id, name: node.name })
    currentId = node.parentId ?? null
  }
  return path
}

async function handlePathClick(folderId: number) {
  await handleFolderClick(folderId)
}

async function ensureFolderInIndex(folderId: number) {
  if (folderIndex.value.has(folderId)) return
  try {
    const res = await getFolder(folderId)
    if (res?.id !== undefined && res?.id !== null) {
      updateFolderIndex([res])
      if (res.parentId) {
        await ensureFolderInIndex(Number(res.parentId))
      }
    }
  } catch (error: any) {
    console.warn('加载目录详情失败', error)
  }
}

async function loadRootFolders() {
  try {
    const res = await getChildren(0)
    childFolders.value = Array.isArray(res) ? res : []
    updateFolderIndex(childFolders.value)
  } catch (error: any) {
    ElMessage.error(error.message || '加载目录失败')
    childFolders.value = []
  }
}


// 文件夹点击事件
async function handleFolderClick(folderId: number) {
  // folderId=0 表示回到首页
  if (!folderId) {
    currentFolderId.value = null
    noteList.value = []
    currentNote.value = null
    editorVisible.value = false
    form.value = { id: null, title: '', content: '', folderId: null }
    await loadRootFolders()
    return
  }
  currentFolderId.value = folderId
  await ensureFolderInIndex(folderId)
  loadChildFolders(folderId)
  loadNotes(folderId)
}

// 加载子文件夹（当前目录下的文件夹）
async function loadChildFolders(folderId: number) {
  try {
    const res = await getChildren(folderId)
    childFolders.value = Array.isArray(res) ? res : []
    updateFolderIndex(childFolders.value)
  } catch (error: any) {
    ElMessage.error(error.message || '加载子目录失败')
    childFolders.value = []
  }
}

// 加载所有笔记用于搜索（可选，主要用于客户端搜索备用方案）
async function loadAllNotesForSearch() {
  try {
    // 使用搜索 API 加载所有笔记（传入空关键字或使用特殊参数）
    // 注意：这里只是预加载，实际搜索还是使用 searchNotes API
    // 如果后端不支持加载所有笔记，可以跳过此步骤
    // 客户端搜索会使用 noteList（当前文件夹的笔记）作为备用
    allNotes.value = []
  } catch (error: any) {
    // 静默失败，不影响主功能
    console.warn('预加载所有笔记失败，将使用后端搜索', error)
  }
}

// 加载笔记列表
async function loadNotes(folderId: number) {
  noteLoading.value = true
  try {
    const res = await listNotes(folderId, 1, 100)
    // 响应拦截器返回的是 res.data，分页数据在 res.records
    noteList.value = res?.records || []
    // 加载所有笔记用于搜索（可选，主要用于客户端搜索备用方案）
    await loadAllNotesForSearch()
    currentNote.value = null
    editorVisible.value = false
    form.value = { id: null, title: '', content: '', folderId }
  } catch (error: any) {
    ElMessage.error(error.message || '加载笔记列表失败')
  } finally {
    noteLoading.value = false
  }
}

// 搜索功能
const filteredNoteList = ref<any[]>([])

async function handleSearch() {
  if (!searchKeyword.value.trim()) {
    handleSearchClear()
    return
  }
  
  isSearchMode.value = true
  noteLoading.value = true
  
  try {
    // 使用后端搜索API
    const res = await searchNotes(searchKeyword.value.trim(), 1, 100)
    const notes = res?.records || []
    
    // 计算相关性分数并排序
    const keyword = searchKeyword.value.trim().toLowerCase()
    const results = notes.map((note: any) => {
      const title = (note.title || '').toLowerCase()
      const content = (note.content || '').toLowerCase()
      
      let score = 0
      let matchedSnippet = ''
      
      // 标题完全匹配（权重最高）
      if (title === keyword) {
        score += 20
      } else if (title.startsWith(keyword)) {
        score += 15
      } else if (title.includes(keyword)) {
        score += 10
      }
      
      // 内容匹配
      if (content.includes(keyword)) {
        score += 5
        const index = content.indexOf(keyword)
        const start = Math.max(0, index - 50)
        const end = Math.min(content.length, index + keyword.length + 50)
        matchedSnippet = note.content.substring(start, end)
        if (start > 0) matchedSnippet = '...' + matchedSnippet
        if (end < content.length) matchedSnippet = matchedSnippet + '...'
      }
      
      return {
        ...note,
        searchScore: score,
        matchedSnippet: matchedSnippet || note.title,
      }
    })
    
    // 按相关性排序
    results.sort((a, b) => b.searchScore - a.searchScore)
    filteredNoteList.value = results
  } catch (error: any) {
    // 如果后端搜索接口不存在，使用前端搜索
    console.warn('后端搜索接口不可用，使用前端搜索', error)
    await performClientSideSearch()
  } finally {
    noteLoading.value = false
  }
}

// 客户端搜索（备用方案）
async function performClientSideSearch() {
  const keyword = searchKeyword.value.trim().toLowerCase()
  const results: any[] = []
  
  // 搜索当前已加载的笔记
  for (const note of noteList.value) {
    // 需要加载笔记详情才能搜索内容
    try {
      const detail = await getNote(note.id)
      const title = (detail.title || '').toLowerCase()
      const content = (detail.content || '').toLowerCase()
      
      let score = 0
      let matchedSnippet = ''
      
      if (title.includes(keyword)) {
        score += 10
        matchedSnippet = detail.title
      }
      
      if (content.includes(keyword)) {
        score += 5
        const index = content.indexOf(keyword)
        const start = Math.max(0, index - 50)
        const end = Math.min(content.length, index + keyword.length + 50)
        matchedSnippet = detail.content.substring(start, end)
        if (start > 0) matchedSnippet = '...' + matchedSnippet
        if (end < content.length) matchedSnippet = matchedSnippet + '...'
      }
      
      if (score > 0) {
        results.push({
          ...detail,
          searchScore: score,
          matchedSnippet,
        })
      }
    } catch (error: any) {
      console.error('加载笔记详情失败', error)
    }
  }
  
  results.sort((a, b) => b.searchScore - a.searchScore)
  filteredNoteList.value = results
}

function handleSearchClear() {
  searchKeyword.value = ''
  isSearchMode.value = false
}

function highlightText(text: string, keyword: string): string {
  if (!keyword || !text) return text
  const regex = new RegExp(`(${keyword})`, 'gi')
  return text.replace(regex, '<mark>$1</mark>')
}

function getSearchSnippet(note: any): string {
  if (!note.matchedSnippet) return ''
  return highlightText(note.matchedSnippet, searchKeyword.value)
}

function getNotePreview(note: any) {
  const content = note?.content || note?.matchedSnippet || ''
  if (!content) return '暂无内容'
  return content.replace(/\s+/g, ' ').trim().slice(0, 120)
}

function formatRelativeTime(timeValue?: string) {
  if (!timeValue) return ''
  const date = new Date(timeValue)
  if (Number.isNaN(date.getTime())) return ''
  const now = new Date()
  const diffMs = now.getTime() - date.getTime()
  const diffMins = Math.floor(diffMs / 60000)
  const diffHours = Math.floor(diffMs / 3600000)
  const diffDays = Math.floor(diffMs / 86400000)

  if (diffMins < 60) return `${diffMins}分钟前`
  if (diffHours < 24) return `${diffHours}小时前`
  if (diffDays < 7) return `${diffDays}天前`
  return date.toLocaleDateString('zh-CN', { month: 'short', day: 'numeric' })
}

// 选择笔记
async function selectNote(row: any) {
  try {
    const res = await getNote(row.id)
    // 响应拦截器返回的是 res.data，所以这里 res 就是笔记对象
    currentNote.value = res
    editorVisible.value = true
    form.value = {
      id: res.id,
      title: res.title,
      content: res.content || '',
      folderId: res.folderId,
    }
  } catch (error: any) {
    ElMessage.error(error.message || '加载笔记失败')
  }
}

// 新建笔记
function handleCreateNote() {
  if (!currentFolderId.value) {
    ElMessage.warning('请先选择文件夹')
    return
  }
  currentNote.value = null
  editorVisible.value = true
  form.value = {
    id: null,
    title: '新建笔记',
    content: '',
    folderId: currentFolderId.value,
  }
}

// 保存笔记
async function saveNote() {
  if (!form.value.folderId) {
    ElMessage.warning('请先选择文件夹')
    return
  }

  saveLoading.value = true
  try {
    if (form.value.id) {
      // 更新
      await updateNote(form.value.id, {
        title: form.value.title,
        content: form.value.content,
        folderId: form.value.folderId,
      })
      ElMessage.success('保存成功')
      // 刷新列表，保证更新时间等展示一致
      loadNotes(form.value.folderId)
    } else {
      // 新建
      const res = await createNote({
        title: form.value.title,
        content: form.value.content,
        folderId: form.value.folderId,
      })
      ElMessage.success('创建成功')
      // 响应拦截器返回的是 res.data，所以这里 res 就是 noteId
      form.value.id = res
      currentNote.value = { ...form.value }
      // 刷新列表
      if (form.value.folderId) {
        loadNotes(form.value.folderId)
      }
    }
  } catch (error: any) {
    ElMessage.error(error.message || '保存失败')
  } finally {
    saveLoading.value = false
  }
}

// 下载笔记
async function handleDownloadNote(noteId: number, title: string) {
  try {
    const response = await downloadNote(noteId)
    
    // 确保是 Blob 对象
    let blob: Blob
    if (response instanceof Blob) {
      blob = response
    } else if (response?.data instanceof Blob) {
      blob = response.data
    } else {
      // 如果不是 Blob，尝试转换
      blob = new Blob([JSON.stringify(response)], { type: 'text/markdown' })
    }
    
    // 创建下载链接
    const url = window.URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    
    // 设置文件名（清理特殊字符）
    const filename = (title || 'note').replace(/[\\/:*?"<>|]/g, '_') + '.md'
    link.download = filename
    
    // 触发下载
    document.body.appendChild(link)
    link.click()
    
    // 清理
    document.body.removeChild(link)
    window.URL.revokeObjectURL(url)
    
    ElMessage.success('下载成功')
  } catch (error: any) {
    ElMessage.error(error.message || '下载失败')
  }
}

// 删除笔记
async function handleDeleteNote(noteId: number) {
  try {
    await ElMessageBox.confirm('确定要删除这条笔记吗？', '提示', {
      type: 'warning',
    })
    await deleteNote(noteId)
    ElMessage.success('删除成功')
    if (currentFolderId.value) {
      loadNotes(currentFolderId.value)
    }
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error(error.message || '删除失败')
    }
  }
}

// 处理el-upload的文件选择（按钮上传）
async function handleFileChange(file: any) {
  const rawFile = file.raw
  if (!rawFile) return
  
  // 验证文件类型
  if (!rawFile.type.startsWith('image/')) {
    ElMessage.warning(`文件 ${rawFile.name} 不是图片格式`)
    return
  }
  
  // 验证文件大小（5MB）
  if (rawFile.size > 5 * 1024 * 1024) {
    ElMessage.warning(`图片 ${rawFile.name} 大小超过5MB`)
    return
  }
  
  uploading.value = true
  try {
    // 上传文件，指定业务模块为 KB_NOTE，关联笔记ID
    const res = await uploadFileWithModule(
      rawFile,
      'KB_NOTE',
      form.value.id || undefined,
    )
    
    // 插入图片到编辑器（Markdown格式）
    const imageMarkdown = `![${res.originalFilename}](${res.url})\n`
    form.value.content += imageMarkdown
    
    ElMessage.success(`图片 ${rawFile.name} 上传成功`)
  } catch (error: any) {
    ElMessage.error(`图片 ${rawFile.name} 上传失败：${error.message || '未知错误'}`)
  } finally {
    uploading.value = false
    // 清空上传组件的文件列表
    if (uploadRef.value) {
      uploadRef.value.clearFiles()
    }
  }
}

// 处理v-md-editor的图片上传（拖拽、粘贴等）
async function handleUploadImage(_event: any, insertImage: any, files: File[]) {
  uploading.value = true
  try {
    // files 是选中的文件列表
    for (const file of files) {
      // 验证文件类型
      if (!file.type.startsWith('image/')) {
        ElMessage.warning(`文件 ${file.name} 不是图片格式`)
        continue
      }
      
      // 验证文件大小（5MB）
      if (file.size > 5 * 1024 * 1024) {
        ElMessage.warning(`图片 ${file.name} 大小超过5MB`)
        continue
      }
      
      try {
        // 上传文件，指定业务模块为 KB_NOTE，关联笔记ID
        const res = await uploadFileWithModule(
          file,
          'KB_NOTE',
          form.value.id || undefined,
        )
        
        // 插入图片到编辑器
        // res.url 是图片访问URL，可以直接用于Markdown
        insertImage({
          url: res.url,
          desc: res.originalFilename,
        })
        
        ElMessage.success(`图片 ${file.name} 上传成功`)
      } catch (error: any) {
        ElMessage.error(`图片 ${file.name} 上传失败：${error.message || '未知错误'}`)
      }
    }
  } finally {
    uploading.value = false
  }
}

// 处理剪贴板图片粘贴
async function handlePaste(e: ClipboardEvent) {
  // 只有在编辑器可见且是编辑模式下才处理
  if (!editorVisible.value || previewVisible.value) return

  // 仅当粘贴发生在 markdown 编辑区域内时才处理
  const target = e.target as Node | null
  console.log('[KB] paste event target:', target)
  if (!target || !editorWrapperRef.value || !editorWrapperRef.value.contains(target)) {
    console.log('[KB] paste ignored: target not inside editorWrapper')
    return
  }

  const clipboardData = e.clipboardData
  console.log('[KB] clipboardData items:', clipboardData?.items?.length)
  if (!clipboardData || !clipboardData.items || clipboardData.items.length === 0) return

  const files: File[] = []
  for (let i = 0; i < clipboardData.items.length; i++) {
    const item = clipboardData.items[i]
    if (!item) {
      continue
    }
    if (item.kind === 'file' && item.type.startsWith('image/')) {
      const file = item.getAsFile()
      if (file) {
        files.push(file)
      }
    }
  }

  if (files.length === 0) return

  // 有图片时，阻止默认粘贴行为，走自定义上传逻辑
  e.preventDefault()
  console.log('[KB] paste with images, count:', files.length)

  // 这里复用 handleUploadImage，自己实现 insertImage，将图片 Markdown 插入到内容末尾
  await handleUploadImage(
    e as any,
    (payload: { url: string; desc?: string }) => {
      const desc = payload.desc || 'image'
      const imageMarkdown = `![${desc}](${payload.url})\n`
      insertAtCursor(imageMarkdown)
    },
    files,
  )
}

// 将文本插入到当前光标/选区位置
function insertAtCursor(text: string) {
  const textarea = editorWrapperRef.value?.querySelector('textarea') as HTMLTextAreaElement | null
  if (!textarea) {
    // 兜底：直接追加
    form.value.content += text
    return
  }
  const start = textarea.selectionStart
  const end = textarea.selectionEnd
  const value = form.value.content || ''
  form.value.content = value.slice(0, start) + text + value.slice(end)
  // 还原光标到插入文本之后
  nextTick(() => {
    const pos = start + text.length
    textarea.setSelectionRange(pos, pos)
    textarea.focus()
  })
}

// 生命周期：快捷键、粘贴图片、初始化笔记
onMounted(async () => {
  document.addEventListener('keydown', (e) => {
    if (e.ctrlKey && e.key === 's') {
      e.preventDefault()
      saveNote()
    }
  })

  document.addEventListener('paste', handlePaste)

  await loadRootFolders()
  
  // 检查是否有noteId参数，如果有则自动打开笔记
  const noteId = route.query.noteId
  if (noteId) {
    const id = typeof noteId === 'string' ? parseInt(noteId) : Number(noteId)
    if (!isNaN(id)) {
      try {
        const res = await getNote(id)
        currentNote.value = res
        editorVisible.value = true
        form.value = {
          id: res.id,
          title: res.title,
          content: res.content || '',
          folderId: res.folderId,
        }
        // 如果当前文件夹ID为空，则加载笔记所在的文件夹
        if (!currentFolderId.value && res.folderId) {
          currentFolderId.value = res.folderId
          await loadNotes(res.folderId)
        }
      } catch (error: any) {
        ElMessage.error(error.message || '加载笔记失败')
      }
    }
  }
})

onBeforeUnmount(() => {
  document.removeEventListener('paste', handlePaste)
})
</script>

<style scoped>
.kb-page {
  padding: 20px 24px 32px;
  background: #fbf6ef;
  min-height: 100vh;
}

.kb-layout {
  display: block;
}

.kb-card {
  border-radius: 16px;
  border: 1px solid #efe4d7;
  background: #fff8ee;
  box-shadow: 0 1px 2px rgba(16, 24, 40, 0.04);
}

.kb-tree-card {
  position: sticky;
  top: 16px;
}

.kb-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
}

.kb-title-group {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.kb-title {
  font-size: 15px;
  font-weight: 600;
  color: #3b2a1a;
}

.kb-subtitle {
  font-size: 12px;
  color: #8c6e53;
}

.kb-right {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.kb-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 6px 0;
}

.kb-page-title {
  font-size: 22px;
  font-weight: 600;
  color: #3b2a1a;
  margin: 0;
}

.kb-page-desc {
  margin: 6px 0 0;
  font-size: 13px;
  color: #9a7b5d;
}

.kb-primary-btn {
  border-radius: 999px;
  padding: 6px 16px;
  background: #e08a4f;
  border: none;
  font-weight: 600;
}

.kb-primary-btn:hover {
  background: #d67f45;
}

.kb-search {
  padding: 0 6px;
}

.kb-search :deep(.el-input__wrapper) {
  border-radius: 999px;
  background: #fff6eb;
  border: 1px solid #f0dcc4;
  box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.7);
  padding: 0 14px;
  height: 42px;
}

.kb-search :deep(.el-input__inner) {
  font-size: 13px;
  color: #4f3522;
  height: 40px;
}

.kb-search :deep(.el-input__prefix) {
  margin-right: 6px;
  color: #8f6d52;
}

.kb-search :deep(.el-input__suffix) {
  color: #8f6d52;
}

.kb-section-header {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  padding: 4px 6px 0;
}

.kb-section-title {
  font-size: 15px;
  font-weight: 600;
  color: #3b2a1a;
}

.kb-section-subtitle {
  font-size: 12px;
  color: #9a7b5d;
}

.kb-path-tabs {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 6px 6px 0;
}

.kb-path-tab {
  border: none;
  background: #fff3e3;
  color: #c46e34;
  padding: 6px 14px;
  border-radius: 999px;
  font-size: 13px;
  cursor: pointer;
  transition: all 0.2s ease;
}

.kb-path-tab:hover {
  background: #ffe6cc;
}

.kb-path-tab.is-active {
  background: #e08a4f;
  color: #fff;
  font-weight: 600;
}

.kb-path-sep {
  color: #d7b59a;
}

.kb-notes {
  min-height: 220px;
}

.kb-notes-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 16px;
}

.kb-folder-card {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px;
  border-radius: 18px;
  background: linear-gradient(140deg, #fff7ec, #fff2e2);
  border: 1px solid #f0dcc4;
  cursor: pointer;
  transition: all 0.2s ease;
  position: relative;
  overflow: hidden;
}

.kb-folder-card::after {
  content: '';
  position: absolute;
  inset: 0;
  border-radius: inherit;
  background: radial-gradient(circle at top right, rgba(224, 138, 79, 0.18), transparent 60%);
  opacity: 0;
  transition: opacity 0.2s ease;
}

.kb-folder-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 12px rgba(20, 14, 5, 0.08);
  border-color: #e7c9a6;
}

.kb-folder-card:hover::after {
  opacity: 1;
}

undefined
.kb-folder-card-body {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.kb-folder-card-title {
  font-size: 15px;
  font-weight: 600;
  color: #3b2a1a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.kb-folder-card-meta {
  font-size: 12px;
  color: #9a7b5d;
}

.kb-folder-card-arrow {
  font-size: 16px;
  color: #d08654;
}

.kb-note-card {
  background: #fffdf8;
  border: 1px solid #efe4d7;
  border-radius: 18px;
  padding: 16px;
  min-height: 160px;
  cursor: pointer;
  box-shadow: 0 2px 4px rgba(20, 14, 5, 0.05);
  transition: all 0.2s ease;
}

.kb-note-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 12px rgba(20, 14, 5, 0.08);
}

.kb-note-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 8px;
}

.kb-note-title {
  font-size: 16px;
  font-weight: 600;
  color: #3b2a1a;
  margin: 0;
  line-height: 1.3;
}

.kb-note-actions {
  display: flex;
  align-items: center;
  gap: 4px;
}

.kb-icon-btn {
  padding: 0;
  height: 30px;
  width: 30px;
  border-radius: 50%;
  color: #9a7b5d;
}

.kb-icon-btn:hover {
  color: #e08a4f;
  background: rgba(224, 138, 79, 0.12);
}

.kb-note-content {
  margin: 14px 0 0;
  font-size: 13px;
  color: #6f5237;
  line-height: 1.6;
  white-space: pre-line;
  min-height: 60px;
  word-break: break-word;
  overflow: hidden;
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
}

.kb-note-footer {
  display: flex;
  justify-content: flex-end;
  margin-top: 12px;
  font-size: 12px;
  color: #9a7b5d;
}

.kb-empty-card {
  background: #fffdf8;
  border: 1px solid #efe4d7;
  border-radius: 16px;
  padding: 32px;
  text-align: center;
  color: #9a7b5d;
}

.kb-preview {
  background: #fff;
  border-radius: 8px;
  padding: 16px;
  min-height: 200px;
  box-shadow: inset 0 0 0 1px #f2f4f7;
}

.kb-editor-actions {
  display: flex;
  align-items: center;
  gap: 8px;
}

.upload-toolbar {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 0;
  border-bottom: 1px solid #f0f0f0;
  margin-bottom: 12px;
}

.upload-tip {
  font-size: 12px;
  color: #909399;
}

.markdown-editor-wrapper {
  position: relative;
}

.upload-overlay {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(255, 255, 255, 0.8);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  z-index: 1000;
  border-radius: 8px;
}

.upload-overlay .is-loading {
  animation: rotating 2s linear infinite;
}

@keyframes rotating {
  0% {
    transform: rotate(0deg);
  }
  100% {
    transform: rotate(360deg);
  }
}

@media (max-width: 980px) {
  .kb-layout {
    grid-template-columns: 1fr;
  }

  .kb-tree-card {
    position: static;
  }
}
</style>

