import { createApp } from 'vue'
import App from './App.vue'
import router from './router'
import ElementPlus from 'element-plus'
import 'element-plus/dist/index.css'
import VMdEditor from './plugins/v-md-editor'
import './style.css'

const app = createApp(App)

app.use(router)
app.use(ElementPlus)
app.use(VMdEditor)

app.mount('#app')
