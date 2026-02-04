/**
 * 统一封装本地存储读写，自动处理 JSON
 */
export function setStorage<T = unknown>(key: string, value: T) {
  try {
    const toStore = typeof value === 'string' ? (value as string) : JSON.stringify(value)
    localStorage.setItem(key, toStore)
  } catch {
    // ignore
  }
}

export function getStorage<T = unknown>(key: string, defaultValue: T | null = null): T | null {
  const raw = localStorage.getItem(key)
  if (raw == null) return defaultValue
  try {
    return (JSON.parse(raw) as T) ?? defaultValue
  } catch {
    // 不是 JSON，直接返回字符串
    return (raw as unknown as T) ?? defaultValue
  }
}

export function removeStorage(key: string) {
  localStorage.removeItem(key)
}

