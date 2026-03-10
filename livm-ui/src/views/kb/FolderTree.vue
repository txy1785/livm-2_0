<template>
  <div class="kb-tree-wrapper">
    <div class="toolbar">
      <el-button size="small" type="primary" class="kb-toolbar-btn" @click="openCreateDialog()">
        新建目录
      </el-button>
      <el-button
        size="small"
        type="danger"
        class="kb-toolbar-btn"
        :disabled="!currentNode"
        @click="handleDelete"
      >
        删除目录
      </el-button>
    </div>

    <el-tree
      ref="treeRef"
      :data="treeData"
      :props="treeProps"
      lazy
      node-key="id"
      :load="loadChildren"
      :highlight-current="true"
      @node-click="onNodeClick"
      v-loading="treeLoading"
      class="kb-tree"
    />

    <el-dialog v-model="createDialogVisible" title="新建目录" width="420px">
      <el-form :model="createForm" label-width="90px">
        <el-form-item label="目录名称">
          <el-input v-model="createForm.name" maxlength="50" show-word-limit />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="createDialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="createLoading" @click="handleCreate">
          确定
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { getChildren, createFolder, deleteFolder } from '@/api/kb/folder'

const emit = defineEmits<{
  (e: 'folder-click', id: number): void
}>()

const treeData = ref<any[]>([])
const treeLoading = ref(false)
const treeRef = ref()

const currentNode = ref<any>(null)

const createDialogVisible = ref(false)
const createLoading = ref(false)
const createForm = ref({
  name: '',
})

const treeProps = {
  label: 'name',
  children: 'children',
  isLeaf: 'leaf',
}

function dedupeById(list: any[]): any[] {
  if (!Array.isArray(list)) return []
  const seen = new Set<number | string>()
  return list.filter((item) => {
    const id = item?.id
    if (id === undefined || id === null) return false
    if (seen.has(id)) return false
    seen.add(id)
    return true
  })
}

async function reloadRoot() {
  try {
    const res = await getChildren(0)
    const list = Array.isArray(res) ? res : []
    // 先清空树数据，避免重复
    treeData.value = []
    // 使用 nextTick 确保清空后再设置新数据
    await new Promise(resolve => setTimeout(resolve, 0))
    treeData.value = dedupeById(list)
    // 重置树组件状态
    if (treeRef.value) {
      treeRef.value.setCurrentKey(null)
    }
  } catch (error: any) {
    console.error('重新加载根节点失败:', error)
    treeData.value = []
  }
}

// 第一次加载根节点
let isMounted = false
onMounted(async () => {
  // 防止重复加载
  if (isMounted) {
    return
  }
  isMounted = true
  
  treeLoading.value = true
  try {
    await reloadRoot()
  } catch (error: any) {
    ElMessage.error(error.message || '加载文件夹失败')
    treeData.value = []
  } finally {
    treeLoading.value = false
  }
})

// 懒加载子节点
const loadChildren = async (node: any, resolve: (data: any[]) => void) => {
  try {
    // 如果节点已经有子节点数据，直接返回（避免重复加载）
    if (node.data.children && Array.isArray(node.data.children) && node.data.children.length > 0) {
      resolve(dedupeById(node.data.children))
      return
    }
    
    const res = await getChildren(node.data.id)
    // 响应拦截器已经返回了 res.data，所以这里 res 就是数组
    const children = dedupeById(Array.isArray(res) ? res : [])
    resolve(children)
  } catch (error: any) {
    ElMessage.error(error.message || '加载子文件夹失败')
    resolve([])
  }
}

// 节点点击
function onNodeClick(data: any) {
  currentNode.value = data
  emit('folder-click', data.id)
}

function openCreateDialog() {
  createForm.value.name = ''
  createDialogVisible.value = true
}

async function handleCreate() {
  const name = createForm.value.name?.trim()
  if (!name) {
    ElMessage.warning('请输入目录名称')
    return
  }

  // 规则：选中目录则新建子目录；未选中则新建根目录
  const parentId = currentNode.value?.id ? Number(currentNode.value.id) : 0

  createLoading.value = true
  try {
    await createFolder({ parentId, name, sort: 0 })
    ElMessage.success('创建成功')
    createDialogVisible.value = false
    // 简化处理：创建后重新拉根节点（保证树状态正确）
    treeLoading.value = true
    await reloadRoot()
  } catch (error: any) {
    ElMessage.error(error.message || '创建失败')
  } finally {
    createLoading.value = false
    treeLoading.value = false
  }
}

async function handleDelete() {
  if (!currentNode.value?.id) return
  try {
    // 轻量确认，避免误删
    const ok = window.confirm(`确定删除目录「${currentNode.value.name}」吗？`)
    if (!ok) return

    await deleteFolder(Number(currentNode.value.id))
    ElMessage.success('删除成功')
    currentNode.value = null
    emit('folder-click', 0)
    treeLoading.value = true
    await reloadRoot()
  } catch (error: any) {
    ElMessage.error(error.message || '删除失败')
  } finally {
    treeLoading.value = false
  }
}
</script>

<style scoped>
.kb-tree-wrapper {
  width: 100%;
}

.toolbar {
  display: flex;
  gap: 8px;
  margin-bottom: 12px;
}

.kb-toolbar-btn {
  border-radius: 999px;
  padding: 4px 14px;
}

.kb-tree {
  width: 100%;
}

.kb-tree :deep(.el-tree-node__content) {
  border-radius: 12px;
  padding: 6px 8px;
  height: auto;
}

.kb-tree :deep(.el-tree-node__content:hover) {
  background: #fbeedd;
}

.kb-tree :deep(.el-tree-node.is-current > .el-tree-node__content) {
  background: #f3d7b7;
  color: #4f3522;
}
</style>

