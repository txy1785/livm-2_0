import VMdEditor from '@kangc/v-md-editor'
import '@kangc/v-md-editor/lib/style/base-editor.css'

// v2.3.18 的 theme 是 CJS/UMD 输出，需要用 `* as` 拿到默认导出
import * as githubThemeModule from '@kangc/v-md-editor/lib/theme/github.js'
import '@kangc/v-md-editor/lib/theme/style/github.css'

import hljs from 'highlight.js'

const githubTheme: any = (githubThemeModule as any).default || githubThemeModule

// 初始化主题（只做一次，全局生效）
VMdEditor.use(githubTheme, { Hljs: hljs })

export default VMdEditor

