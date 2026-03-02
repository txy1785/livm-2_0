import { defineStore } from 'pinia'
import { getStorage, setStorage } from '@/utils/storage'

export type AppTheme = 'light' | 'dark' | 'system'

interface AppState {
  theme: AppTheme
  sidebarCollapsed: boolean
  globalLoading: boolean
  loadingMessage: string // 加载提示信息
}

const THEME_KEY = 'app_theme'
const SIDEBAR_KEY = 'app_sidebar_collapsed'

function loadInitialState(): AppState {
  const storedTheme = (getStorage<AppTheme | null>(THEME_KEY, 'light') as AppTheme) || 'light'
  const sidebarCollapsed = getStorage<boolean>(SIDEBAR_KEY, false) ?? false

  return {
    theme: storedTheme,
    sidebarCollapsed,
    globalLoading: false,
    loadingMessage: '加载中，请稍候...',
  }
}

export const useAppStore = defineStore('app', {
  state: (): AppState => loadInitialState(),

  actions: {
    setTheme(theme: AppTheme) {
      this.theme = theme
      setStorage(THEME_KEY, theme)
      // 预留：这里可以同步设置到 document.documentElement 的 class 上，配合 CSS 变量实现切换
    },

    toggleSidebar(collapsed?: boolean) {
      if (typeof collapsed === 'boolean') {
        this.sidebarCollapsed = collapsed
      } else {
        this.sidebarCollapsed = !this.sidebarCollapsed
      }
      setStorage(SIDEBAR_KEY, this.sidebarCollapsed)
    },

    setGlobalLoading(loading: boolean, message?: string) {
      this.globalLoading = loading
      if (message !== undefined) {
        this.loadingMessage = message
      } else if (!loading) {
        // 关闭加载时恢复默认消息
        this.loadingMessage = '加载中，请稍候...'
      }
    },
  },
})

