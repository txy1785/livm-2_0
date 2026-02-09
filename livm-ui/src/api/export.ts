import request from '@/utils/request'

/**
 * 导出任务为CSV
 */
export const exportTasksToCsv = () => {
  return request.get('/api/front/export/tasks/csv', {
    responseType: 'blob',
  })
}

/**
 * 导入任务CSV
 */
export const importTasksFromCsv = (file: File) => {
  const formData = new FormData()
  formData.append('file', file)
  return request.post('/api/front/export/tasks/csv/import', formData, {
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}
