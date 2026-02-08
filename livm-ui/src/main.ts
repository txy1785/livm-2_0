import { createApp } from 'vue'
import { createPinia } from 'pinia'
import App from './App.vue'
import router from './router'
import ElementPlus from 'element-plus'
import 'element-plus/dist/index.css'
import VMdEditor from './plugins/v-md-editor'
import './style.css'

// 抑制 ResizeObserver 警告（这是浏览器的一个已知问题，不影响功能）
const resizeObserverLoopErrRe = /^[^(]*ResizeObserver loop/
const originalError = console.error
console.error = (...args: any[]) => {
  if (resizeObserverLoopErrRe.test(args[0])) {
    return
  }
  originalError.apply(console, args)
}

const app = createApp(App)
const pinia = createPinia()

app.use(pinia)
app.use(router)
app.use(ElementPlus)
app.use(VMdEditor)

app.mount('#app')
