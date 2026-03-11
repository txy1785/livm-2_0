import request from '@/utils/request'

// 获取子文件夹列表
export const getChildren = (parentId: number) =>
  request.get('/api/front/folders/children', {
    params: { parentId },
  })

// 获取文件夹详情
export const getFolder = (id: number) => request.get(`/api/front/folders/${id}`)

// 新建文件夹
export const createFolder = (data: {
  parentId: number
  name: string
  sort?: number
}) => request.post('/api/front/folders', data)

// 重命名 / 移动文件夹
export const renameFolder = (
  id: number,
  data: {
    name: string
    parentId?: number
    sort?: number
  },
) => request.put(`/api/front/folders/${id}`, data)

// 删除文件夹
export const deleteFolder = (id: number) =>
  request.delete(`/api/front/folders/${id}`)
