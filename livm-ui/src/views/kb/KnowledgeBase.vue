<template>
  <div class="kb-page">
    <div class="kb-layout">
      <!-- 左侧：目录 -->
      <section class="kb-left">
        <el-card class="kb-card" shadow="never">
          <template #header>
            <div class="kb-card-header">
              <span class="kb-title">目录</span>
            </div>
          </template>
          <FolderTree @folder-click="handleFolderClick" />
        </el-card>
      </section>

      <!-- 右侧：笔记 -->
      <section class="kb-right">
        <!-- 子目录区：模仿资源管理器，同一目录下先列出子文件夹 -->
        <el-card
          v-if="currentFolderId !== null"
          class="kb-card kb-children"
          shadow="never"
        >
          <template #header>
            <div class="kb-card-header">
              <span class="kb-title">子目录 ({{ childFolders.length }})</span>
            </div>
          </template>
          <div v-if="childFolders.length === 0" class="kb-empty-text">
            当前目录下暂无子目录
          </div>
          <el-row v-else :gutter="8" class="kb-folder-row">
            <el-col
              v-for="folder in childFolders"
              :key="folder.id"
              :xs="12"
              :sm="8"
              :md="6"
              :lg="6"
            >
              <div class="kb-folder-item card-hover-zoom" @click="handleFolderClick(folder.id)">
                <div class="kb-folder-icon">📁</div>
                <div class="kb-folder-name" :title="folder.name">
                  {{ folder.name }}
                </div>
              </div>
            </el-col>
          </el-row>
        </el-card>

        <el-card class="kb-card kb-notes card-hover-zoom" shadow="never">
          <template #header>
            <div class="kb-card-header">
              <span class="kb-title">笔记列表 ({{ noteList.length }})</span>
              <el-button type="primary" size="small" @click="handleCreateNote">
                新建笔记
              </el-button>
            </div>
          </template>

          <el-table
            :data="noteList"
            v-loading="noteLoading"
            @row-click="selectNote"
            highlight-current-row
            height="220"
          >
            <el-table-column prop="title" label="标题" />
            <el-table-column prop="updateTime" label="更新时间" width="180" />
            <el-table-column label="操作" width="110">
              <template #default="{ row }">
                <el-button
                  type="danger"
                  size="small"
                  @click.stop="handleDeleteNote(row.id)"
                >
                  删除
                </el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-card>

        <el-card v-if="editorVisible" class="kb-card kb-editor card-fade-up" shadow="never">
          <template #header>
            <div class="kb-card-header" style="align-items:flex-start;">
              <el-input
                v-model="form.title"
                placeholder="笔记标题"
                style="max-width: 420px"
              />
              <div style="display:flex;align-items:center;gap:8px">
                <el-button :type="!previewVisible ? 'primary' : 'default'" size="small" @click="previewVisible = false">编辑</el-button>
                <el-button :type="previewVisible ? 'primary' : 'default'" size="small" @click="previewVisible = true">预览</el-button>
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

          <div v-if="!previewVisible">
            <v-md-editor v-model="form.content" height="520px" />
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
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import FolderTree from './FolderTree.vue'
import {
  listNotes,
  getNote,
  createNote,
  updateNote,
  deleteNote,
} from '@/api/kb/note'
import { getChildren } from '@/api/kb/folder'

const route = useRoute()

const currentFolderId = ref<number | null>(null)
const noteList = ref<any[]>([])
const noteLoading = ref(false)
const currentNote = ref<any>(null)
const saveLoading = ref(false)
const editorVisible = ref(false)
const childFolders = ref<any[]>([])

const form = ref({
  id: null as number | null,
  title: '',
  content: '',
  folderId: null as number | null,
})
const previewVisible = ref(false)

// 文件夹点击事件
function handleFolderClick(folderId: number) {
  // folderId=0 表示未选中（例如删除目录后重置）
  if (!folderId) {
    currentFolderId.value = null
    childFolders.value = []
    noteList.value = []
    currentNote.value = null
    editorVisible.value = false
    form.value = { id: null, title: '', content: '', folderId: null }
    return
  }
  currentFolderId.value = folderId
  loadChildFolders(folderId)
  loadNotes(folderId)
}

// 加载子文件夹（当前目录下的文件夹）
async function loadChildFolders(folderId: number) {
  try {
    const res = await getChildren(folderId)
    childFolders.value = Array.isArray(res) ? res : []
  } catch (error: any) {
    ElMessage.error(error.message || '加载子目录失败')
    childFolders.value = []
  }
}

// 加载笔记列表
async function loadNotes(folderId: number) {
  noteLoading.value = true
  try {
    const res = await listNotes(folderId, 1, 100)
    // 响应拦截器返回的是 res.data，分页数据在 res.records
    noteList.value = res?.records || []
    currentNote.value = null
    editorVisible.value = false
    form.value = { id: null, title: '', content: '', folderId }
  } catch (error: any) {
    ElMessage.error(error.message || '加载笔记列表失败')
  } finally {
    noteLoading.value = false
  }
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

// 快捷键保存
onMounted(async () => {
  document.addEventListener('keydown', (e) => {
    if (e.ctrlKey && e.key === 's') {
      e.preventDefault()
      saveNote()
    }
  })
  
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
</script>

<style scoped>
.kb-page {
  padding: 16px 20px;
}

.kb-layout {
  display: grid;
  grid-template-columns: 320px 1fr;
  gap: 16px;
  align-items: start;
}

.kb-card {
  border-radius: 12px;
}

.kb-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
}

.kb-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}

.kb-actions {
  display: flex;
  gap: 8px;
}

.kb-right {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.kb-children {
  padding-bottom: 8px;
}

.kb-folder-row {
  margin-top: 4px;
}

.kb-folder-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px 10px;
  border-radius: 10px;
  background: #fafafa;
  cursor: pointer;
  transition: background 0.18s ease;
}

.kb-folder-item:hover {
  background: #f0f4ff;
}

.kb-folder-icon {
  font-size: 18px;
}

.kb-folder-name {
  font-size: 13px;
  color: #303133;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.kb-preview {
  background: #fff;
  border-radius: 8px;
  padding: 16px;
  min-height: 200px;
  box-shadow: inset 0 0 0 1px #f2f4f7;
}

@media (max-width: 980px) {
  .kb-layout {
    grid-template-columns: 1fr;
  }
}
</style>

