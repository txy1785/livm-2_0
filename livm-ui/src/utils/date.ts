export type DateInput = Date | string | number | undefined | null

/**
 * 统一日期格式：YYYY-MM-DD
 */
export function formatDate(input: DateInput): string {
  if (!input) return ''
  const date = input instanceof Date ? input : new Date(input)
  if (isNaN(date.getTime())) return ''
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

/**
 * 统一日期时间格式：YYYY-MM-DD HH:mm
 */
export function formatDateTime(input: DateInput): string {
  if (!input) return ''
  const date = input instanceof Date ? input : new Date(input)
  if (isNaN(date.getTime())) return ''
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  const hours = String(date.getHours()).padStart(2, '0')
  const minutes = String(date.getMinutes()).padStart(2, '0')
  return `${year}-${month}-${day} ${hours}:${minutes}`
}

/**
 * 将 Date 转为 YYYY-MM-DD（专用于查询参数）
 */
export function formatDateForQuery(date: Date): string {
  return formatDate(date)
}

