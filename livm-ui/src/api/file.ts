import request from '@/utils/request'

/**
 * 文件上传（默认业务模块为 ASSET_LIB）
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
    bizModule?: string
    bizId?: number
  }>('/api/front/files/upload', formData, {
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}

/**
 * 文件上传（支持指定业务模块）
 * @param file 文件对象
 * @param bizModule 业务模块（可选，默认为 ASSET_LIB）
 * @param bizId 关联业务ID（可选）
 * @returns 文件信息
 */
export const uploadFileWithModule = (
  file: File,
  bizModule?: string,
  bizId?: number,
) => {
  const formData = new FormData()
  formData.append('file', file)
  if (bizModule) {
    formData.append('bizModule', bizModule)
  }
  if (bizId !== undefined) {
    formData.append('bizId', String(bizId))
  }
  return request.post<{
    id: number
    originalFilename: string
    url: string
    thumbnailUrl: string | null
    fileSize: number
    mimeType: string
    fileType: string
    bizModule?: string
    bizId?: number
  }>('/api/front/files/upload/with-module', formData, {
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