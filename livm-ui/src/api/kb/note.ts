import request from '@/utils/request'

// 获取笔记列表（分页）
export const listNotes = (folderId: number, page = 1, size = 10) =>
  request.get('/api/front/notes', {
    params: { folderId, pageNum: page, pageSize: size },
  })

// 获取笔记详情
export const getNote = (id: number) =>
  request.get(`/api/front/notes/${id}`)

// 新建笔记
export const createNote = (data: {
  folderId: number
  title: string
  content?: string
}) => request.post('/api/front/notes', data)

// 更新笔记
export const updateNote = (
  id: number,
  data: {
    folderId: number
    title: string
    content?: string
  },
) => request.put(`/api/front/notes/${id}`, data)

// 删除笔记
export const deleteNote = (id: number) =>
  request.delete(`/api/front/notes/${id}`)
