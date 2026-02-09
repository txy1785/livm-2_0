import { defineStore } from 'pinia'
import { ref, watch } from 'vue'

export const useThemeStore = defineStore('theme', () => {
  const theme = ref<'light' | 'dark' | 'auto'>('light')
  
  // 从localStorage加载主题设置
  const savedTheme = localStorage.getItem('theme') as 'light' | 'dark' | 'auto' | null
  if (savedTheme) {
    theme.value = savedTheme
  }
  
  // 应用主题
  function applyTheme(newTheme: 'light' | 'dark' | 'auto') {
    theme.value = newTheme
    localStorage.setItem('theme', newTheme)
    
    const root = document.documentElement
    if (newTheme === 'auto') {
      // 跟随系统设置
      const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches
      root.classList.toggle('dark', prefersDark)
    } else {
      root.classList.toggle('dark', newTheme === 'dark')
    }
  }
  
  // 初始化主题
  applyTheme(theme.value)
  
  // 监听系统主题变化（当设置为auto时）
  if (theme.value === 'auto') {
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (e) => {
      if (theme.value === 'auto') {
        document.documentElement.classList.toggle('dark', e.matches)
      }
    })
  }
  
  // 监听主题变化
  watch(theme, (newTheme) => {
    applyTheme(newTheme)
  })
  
  return {
    theme,
    applyTheme,
  }
})
