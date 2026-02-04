/**
 * 邮箱格式校验
 */
export function isEmail(value: string): boolean {
  if (!value) return false
  const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
  return re.test(value)
}

/**
 * 简单手机号校验（中国大陆 11 位）
 */
export function isMobile(value: string): boolean {
  if (!value) return false
  const re = /^1[3-9]\d{9}$/
  return re.test(value)
}

/**
 * 密码强度：至少 8 位，包含字母和数字
 */
export function isStrongPassword(value: string): boolean {
  if (!value) return false
  if (value.length < 8) return false
  const hasLetter = /[A-Za-z]/.test(value)
  const hasDigit = /\d/.test(value)
  return hasLetter && hasDigit
}

