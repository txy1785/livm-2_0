import { defineStore } from 'pinia'
import { getStorage, setStorage, removeStorage } from '@/utils/storage'

export interface UserInfo {
  id?: number
  username?: string
  nickname?: string
  avatar?: string
  roles?: string[]
}

interface UserState {
  token: string
  userInfo: UserInfo | null
}

const TOKEN_KEY = 'token'
const USER_INFO_KEY = 'user_info'

function loadInitialState(): UserState {
  const token = (getStorage<string | null>(TOKEN_KEY, '') as string) || ''
  const userInfo = getStorage<UserInfo | null>(USER_INFO_KEY, null)
  return { token, userInfo }
}

export const useUserStore = defineStore('user', {
  state: (): UserState => loadInitialState(),

  getters: {
    isLoggedIn: (state) => !!state.token,
  },

  actions: {
    setToken(token: string) {
      this.token = token
      if (token) {
        setStorage(TOKEN_KEY, token)
      } else {
        removeStorage(TOKEN_KEY)
      }
    },

    setUserInfo(info: UserInfo | null) {
      this.userInfo = info
      if (info) {
        setStorage(USER_INFO_KEY, info)
      } else {
        removeStorage(USER_INFO_KEY)
      }
    },

    logout() {
      this.setToken('')
      this.setUserInfo(null)
    },
  },
})

