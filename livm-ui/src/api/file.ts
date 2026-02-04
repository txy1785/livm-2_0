import request from '@/utils/request'

/**
 * 文件上传
 * @param file 文件对象
 * @returns 文件信息
 */
export const uploadFile = (file: File) => {
  const formData = new FormData()
  formData.append('file', file)
  return request.post<{
    id: number
    originalFilename: string
    url: string
    thumbnailUrl: string | null
    fileSize: number
    mimeType: string
    fileType: string
  }>('/api/front/files/upload', formData, {
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}

/**
 * 删除文件
 * @param fileId 文件ID
 */
export const deleteFile = (fileId: number) =>
  request.delete(`/api/front/files/${fileId}`)

/**
 * 获取文件信息
 * @param fileId 文件ID
 */
export const getFileInfo = (fileId: number) =>
  request.get(`/api/front/files/${fileId}`)

/**
 * 获取文件列表
 * @param params 查询参数
 */
export const listFiles = (params: {
  fileType?: string
  pageNum?: number
  pageSize?: number
}) => request.get('/api/front/files/list', { params })

/**
 * 获取文件访问URL
 * @param fileId 文件ID
 */
export const getFileUrl = (fileId: number) => `/api/front/files/access/${fileId}`

/**
 * 获取缩略图URL
 * @param fileId 文件ID
 */
export const getThumbnailUrl = (fileId: number) =>
  `/api/front/files/thumbnails/${fileId}`