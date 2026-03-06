# 角色与任务

你是一个精通 Spring Boot 3、Spring AI 和 Vue 3 + TypeScript 的全栈开发专家。
请帮我重构项目中 AI 助手（Function Calling）相关的工具类代码，并同步检查/修改前端解析逻辑。

# 背景说明

目前在 `livm-ai` 模块下的 `FinanceAiTools.java` 和 `ScheduleAiTools.java` 中，AI Tool 方法（如 `prepareScheduleDraft`）的返回值是手动通过 `ObjectMapper` 拼接并序列化的 JSON 字符串。
这种做法不规范、代码臃肿，且不利于 Spring AI 原生的序列化处理。我希望将其改造为**直接返回 Java 对象（利用 Java 16+ 的 Record 语法）**。

# 具体改造步骤要求：

## 第一步：后端基础数据结构改造 (Java)

1. 在 `livm-ai` 模块下（例如 `com.yct.livm.ai.model` 或 `vo` 包下），新增通用的 Record 记录类，用于替代手动拼接的 JSON 结构。
   - 创建通用的卡片响应体：`public record AiCardResponse<T>(String action, T data) {}`
   - 创建日程草稿数据体：`public record ScheduleDraftData(String title, String scheduleDate, String startTime, String endTime) {}`
   - 创建财务草稿数据体：`public record FinanceDraftData(Integer recordType, BigDecimal amount, String recordDate, Long accountId, Long categoryId, String remark) {}`

## 第二步：后端 Tool 工具类重构 (Java)

1. 修改 `FinanceAiTools.java`：
   - 移除 `ObjectMapper` 及其相关注入和导包。
   - 将 `prepareFinanceRecordDraft` 的返回值从 `String` 改为 `AiCardResponse<FinanceDraftData>`。
   - 移除内部的 `try-catch (JsonProcessingException e)` 块。
   - 直接实例化并返回 `AiCardResponse` 对象，`action` 保持为 `"SHOW_FINANCE_RECORD_CARD"`。
2. 修改 `ScheduleAiTools.java`：
   - 同样移除 `ObjectMapper` 和冗余的异常捕获。
   - 将 `prepareScheduleDraft` 的返回值从 `String` 改为 `AiCardResponse<ScheduleDraftData>`。
   - 直接实例化并返回对象，`action` 保持为 `"SHOW_SCHEDULE_CARD"`。

## 第三步：前端逻辑适配与健壮性优化 (Vue 3 / TS)

1. 请全局搜索前端代码（重点检查 `livm-ui/src/components/AiChatWindow.vue` 或相关的聊天消息渲染组件）。
2. 后端 Tool 返回对象后，大模型最终输出给前端的文本仍然是 JSON 结构，但大模型可能会在外面包裹 Markdown 代码块（如 ```json ... ```）。
3. 请确保前端解析 AI 响应文本时，具备**健壮的 JSON 提取和解析逻辑**：
   - 如果前端目前是直接 `JSON.parse(content)`，请帮我封装一个提取纯 JSON 字符串的正则匹配函数，剥离可能存在的 Markdown 代码块标记。
   - 确保 `action` 等于 `SHOW_SCHEDULE_CARD` 或 `SHOW_FINANCE_RECORD_CARD` 时，依然能正确唤起前端的确认卡片组件。

请一步步执行，先展示后端的改造代码，再展示前端的优化代码。确保代码符合项目原有的规范，没有语法错误！