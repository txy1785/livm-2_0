// livm-ui/src/api/asset.ts
import request from '@/utils/request'

/**
 * 文件资产列表项（对应后端 FileVO）
 */
export interface AssetFileItem {
  id: number
  originalFilename: string
  url: string
  thumbnailUrl?: string
  fileSize: number
  mimeType: string
  fileType: string
  bizModule?: string      // 业务模块
  bizId?: number          // 关联业务ID
  createTime: string
}

/**
 * 文件上传返回 DTO（对应后端 FileUploadDTO）
 */
export interface AssetUploadResult {
  id: number
  originalFilename: string
  url: string
  thumbnailUrl?: string
  fileSize: number
  mimeType: string
  fileType: string
  bizModule?: string      // 业务模块
  bizId?: number          // 关联业务ID
}

/**
 * 文件列表查询参数
 * 与后端 FileQueryDTO + Controller 参数对应
 */
export interface AssetListQuery {
  pageNum?: number
  pageSize?: number
  fileType?: string
  keyword?: string
  bizModule?: string      // 业务模块过滤
  bizId?: number         // 关联业务ID过滤
  startTime?: string // yyyy-MM-dd HH:mm:ss
  endTime?: string   // yyyy-MM-dd HH:mm:ss
}

/**
 * 通用分页结果
 * 这里使用 any 是为了兼容后端 MyBatis-Plus IPage 结构
 * 你也可以根据实际返回结构写成更严格的类型
 */
export interface PageResult<T> {
  records: T[]
  total: number
  size: number
  current: number
  pages: number
}

/**
 * 分页查询当前用户的文件资产列表
 */
export const listAssetFiles = (
  params: AssetListQuery,
): Promise<PageResult<AssetFileItem>> => {
  const { pageNum = 1, pageSize = 20, ...rest } = params
  return request.get('/api/front/files/list', {
    params: {
      pageNum,
      pageSize,
      ...rest,
    },
  })
}

/**
 * 上传文件到个人资产库（默认）
 *
 * 注意：需要使用 multipart/form-data
 */
export const uploadAssetFile = (file: File): Promise<AssetUploadResult> => {
  const formData = new FormData()
  formData.append('file', file)

  return request.post('/api/front/files/upload', formData, {
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}

/**
 * 上传文件到知识库（大模型学习用）
 *
 * 注意：需要使用 multipart/form-data
 */
export const uploadKnowledgeFile = (file: File): Promise<AssetUploadResult> => {
  const formData = new FormData()
  formData.append('file', file)

  return request.post('/api/front/files/upload/knowledge', formData, {
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}

/**
 * 删除文件资产
 */
export const deleteAssetFile = (id: number): Promise<boolean> => {
  return request.delete(`/api/front/files/${id}`)
}

/**
 * 获取单个文件信息
 */
export const getAssetFileInfo = (id: number): Promise<AssetFileItem> => {
  return request.get(`/api/front/files/${id}`)
}

/**
 * 获取文件预览 URL（原图）
 *
 * 一般不需要额外请求，直接在 <img> 等标签中使用该 URL 即可。
 */
export const getAssetAccessUrl = (id: number): string => {
  return `/api/front/files/access/${id}`
}

/**
 * 获取缩略图 URL（如果没有缩略图会回退到原图）
 */
export const getAssetThumbnailUrl = (id: number): string => {
  return `/api/front/files/thumbnails/${id}`
}

/**
 * 查询知识库文件列表（只返回 AI_KNOWLEDGE 模块的文件）
 */
export const listKnowledgeFiles = (
  params: Omit<AssetListQuery, 'bizModule'>,
): Promise<PageResult<AssetFileItem>> => {
  const { pageNum = 1, pageSize = 20, ...rest } = params
  return request.get('/api/front/files/knowledge/list', {
    params: {
      pageNum,
      pageSize,
      ...rest,
    },
  })
}