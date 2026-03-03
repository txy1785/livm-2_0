## 第九阶段：Spring AI 接入阿里云 Qwen3.5-plus 开发文档

本阶段目标：在现有 `livm` 项目中，基于 **Spring AI** 集成阿里云 **Qwen3.5-plus** 大模型，先完成一条「最小可用」的**流式聊天接口**，用于后续功能扩展与联调。

> 说明：本文档只做设计与开发指引，不在文档中写入真实线上密钥。实际编码时请使用配置文件 + 环境变量的方式注入 API Key。

---

## 一、整体设计与接入方案

- **技术栈选择**
  - **后端框架**：Spring Boot（与当前 `livm` 各模块一致）
  - **大模型客户端**：Spring AI 官方（使用阿里云 DashScope/Qwen 支持）
  - **模型**：`qwen-3.5-plus`
  - **功能范围（本阶段）**：
    - 提供 1 个**普通聊天接口**（非流式），便于快速 Debug。
    - 提供 1 个**流式聊天接口**（SSE 或 WebFlux streaming），用于前端实时展示。

- **集成策略**
  - 采用 **Spring AI Alibaba / DashScope** Starter 方案（如遇版本冲突，可退化为 OpenAI 兼容协议接入，届时再单独补文档）。
  - 统一在配置文件中维护模型参数与 API Key，避免在代码中硬编码。
  - 在单一模块中先做**试点集成**，推荐放在：`livm-web-front` 或 `livm-web-admin` 中（后续根据你对模块职责的定位最终确认）。

---

## 二、Maven 依赖与版本约定

> 目标：只在需要接入 Spring AI 的后端模块中添加依赖，不影响其他模块。

### 2.1 根工程（父 `pom.xml`）建议

- 如尚未引入 Spring Milestones 仓库，可在父 `pom.xml` 中新增：

```xml
<repositories>
    <repository>
        <id>spring-milestones</id>
        <name>Spring Milestones</name>
        <url>https://repo.spring.io/milestone</url>
    </repository>
</repositories>
```

> 实际添加前请先检查根 `pom.xml` 是否已经有类似配置，避免重复。

### 2.2 具体接入模块的依赖

假设我们选择在 `livm-web-front` 模块中做后端接口（仅示例，最终按你确认的模块为准），则在对应模块 `pom.xml` 中添加：

```xml
<dependency>
    <groupId>org.springframework.ai</groupId>
    <artifactId>spring-ai-bom</artifactId>
    <version>1.0.0-M5</version>
    <type>pom</type>
    <scope>import</scope>
</dependency>
```

以及阿里云 DashScope 相关依赖（根据最新官方文档，可能为以下两类路径之一，实际以你选的方案为准）：

```xml
<!-- Spring AI DashScope 支持（示例） -->
<dependency>
    <groupId>org.springframework.ai</groupId>
    <artifactId>spring-ai-dashscope-spring-boot-starter</artifactId>
</dependency>
```

或若采用阿里云社区版 Starter（示例，视你选型是否采用）：

```xml
<dependency>
    <groupId>com.alibaba.cloud.ai</groupId>
    <artifactId>spring-ai-alibaba-starter</artifactId>
    <version>1.0.0-M5.1</version>
</dependency>
```

> 实际实现阶段：  
> - 建议先锁定 **一个**方案（Spring 官方 DashScope Starter 或阿里云 Spring AI Alibaba Starter）再实施。  
> - 若你更偏向官方维护，可以优先试 Spring 官方 DashScope Starter；如果想与阿里云生态对齐，可以选 Alibaba Starter。

---

## 三、配置文件设计（API Key 注入）

### 3.1 配置文件结构规划

- 全局约定使用 `application.yml` 或模块级 `application-*.yml` 进行配置。
- 推荐配置结构（以 DashScope 为例）：

```yaml
spring:
  ai:
    dashscope:
      api-key: ${LIVM_QWEN_API_KEY:dummy-placeholder}
      chat:
        options:
          model: qwen-3.5-plus
          temperature: 0.7
          top-p: 0.8
          max-tokens: 2000
```

说明：
- **`api-key`**：不直接写真实值，通过环境变量 `LIVM_QWEN_API_KEY` 注入。
- **默认值 `dummy-placeholder`**：防止本地忘记配置时应用启动报空指针，但调用时会报鉴权错误，利于定位。

### 3.2 环境变量与本地开发实践

- 本地开发（Windows PowerShell 举例）：

```powershell
$env:LIVM_QWEN_API_KEY="你的真实APIKey"
```

- IDEA/开发工具中：
  - 可以在 Run/Debug Configuration 中配置 `Environment variables`：`LIVM_QWEN_API_KEY=你的真实APIKey`。

> 你的真实 Key（如：`sk-...`）**不写入代码仓库**，只在本地环境或 CI/CD Secret 中配置。

---

## 四、Spring AI 客户端 Bean 设计

根据 Spring AI 官方建议，可以通过自动配置直接注入，也可以手动构建。这里给出一种通用写法，便于后续扩展：

### 4.1 ChatClient 构建思路

- 使用 `ChatClient.Builder` 构建一个带默认 System Prompt & Chat Memory 的客户端。
- 在配置类中注册一个可复用的 `ChatClient` Bean，用于注入到 Controller / Service。

### 4.2 配置类设计示例（非最终代码，仅接口级设计）

```java
@Configuration
public class QwenChatConfig {

    // 这里的 DashScopeChatModel 具体类型名称，以最终接入包为准
    @Bean
    public ChatClient qwenChatClient(ChatClient.Builder chatClientBuilder) {
        return chatClientBuilder
                .defaultSystem("你是一个帮助用户管理生活与学习的智能助手。")
                // 如需开启简单记忆，可在此配置 Memory Advisor
                // .defaultAdvisors(new MessageChatMemoryAdvisor(new InMemoryChatMemory()))
                .build();
    }
}
```

> 实际落地时，`ChatClient.Builder` 的注入方式依赖具体 Starter 的自动配置，这部分在编码阶段再按真实类型微调。

---

## 五、接口设计：基础聊天 + 流式聊天

### 5.1 路由与命名约定

- 模块：待定（建议：`livm-web-front`，集中对前端开放 API）。
- 控制器类建议：`QwenChatController`。
- 路由设计：
  - **普通聊天**：`POST /api/ai/chat`
  - **流式聊天**：`POST /api/ai/chat/stream`

> 统一使用 `POST`，便于请求体扩展更多上下文信息（会话 ID、业务场景等）。

### 5.2 请求 / 响应模型草案

#### 5.2.1 请求模型（`ChatRequest`）

字段建议：
- `String message`：用户输入消息（必填）。
- `String sessionId`：会话 ID（选填，后续用于多轮对话记忆绑定）。
- `String scene`：业务场景标识（如 `daily_plan`, `study_help`，后续优化 Prompt 时有用）。

#### 5.2.2 非流式响应模型（`ChatResponse`）

字段建议：
- `String reply`：大模型回复内容。
- `String sessionId`：会话 ID（如果需要在后端生成新的会话 ID 也在这里返回）。
- `Long latency`：耗时（毫秒，便于排查性能）。

#### 5.2.3 流式响应

- 技术方案建议：
  - 若当前模块已使用 **Spring WebFlux**，可以使用 `Flux<ServerSentEvent<String>>` 或 `Flux<String>`。
  - 若当前项目以 Servlet 为主，也可以简单使用 `text/event-stream` + 手动 flush 输出流。
- 本阶段目标：**先跑通 WebFlux/SSE 方案**，前端只需按 SSE 规范读取文本片段即可。

---

## 六、控制器行为设计（逻辑层面）

### 6.1 普通聊天接口 `/api/ai/chat`

处理流程：
1. 校验请求参数（`message` 非空）。
2. 将用户输入包装为 Spring AI Chat Prompt（可带上系统提示与场景信息）。
3. 调用 `ChatClient` 的同步 `call()` 方法获取完整回复。
4. 记录请求/响应日志（注意脱敏，不记录用户敏感信息）。
5. 返回 `ChatResponse` JSON。

异常处理：
- 网络错误 / 模型调用异常：
  - 记录错误日志。
  - 返回统一业务错误码，如：`AI_CALL_FAILED`，并携带友好提示（“AI 服务暂时不可用，请稍后重试”）。

### 6.2 流式聊天接口 `/api/ai/chat/stream`

处理流程：
1. 校验请求参数。
2. 使用 Spring AI 的流式调用能力（如 `stream()`），获取 token 级别或片段级别响应。
3. 将片段包装为 SSE 事件（或直接输出字符串流）。
4. 在前端侧按事件顺序拼接展示。

注意事项：
- 需要注意响应超时与客户端中断（前端关闭连接）时的资源释放。
- 在生产环境中建议加入简单限流或鉴权，避免滥用。

---

## 七、测试方案（本阶段重点：先跑通）

### 7.1 本地配置与启动

1. 在本地环境配置环境变量：`LIVM_QWEN_API_KEY` 为你的真实 Key。
2. 在选定模块添加 Maven 依赖与 `application.yml` 配置。
3. 启动对应 Spring Boot 应用（如 `livm-web-front` 对应的启动类）。

### 7.2 手工测试普通聊天接口

- 使用 Postman / Apifox / curl：

```bash
curl -X POST "http://localhost:8080/api/ai/chat" ^
  -H "Content-Type: application/json" ^
  -d "{ \"message\": \"帮我规划一下今天的学习和运动安排\" }"
```

预期结果：
- HTTP 200。
- 返回 JSON 中 `reply` 字段为一段合理的中文规划建议。

### 7.3 手工测试流式聊天接口

- 若使用 SSE，可在浏览器 / curl 中测试：

```bash
curl -N -X POST "http://localhost:8080/api/ai/chat/stream" ^
  -H "Content-Type: application/json" ^
  -d "{ \"message\": \"给我讲一个与时间管理相关的小故事\" }"
```

预期结果：
- 终端逐步输出多个数据块，整体拼接后形成完整回答。

---

## 八、新增独立模块 `livm-ai` 的设计

> 目标：将所有大模型相关能力（Spring AI、Qwen3.5-plus 等）从现有业务模块中抽离，集中到一个独立的后端模块 `livm-ai` 中，便于后续扩展与维护。

### 8.1 模块职责定位

- **`livm-ai` 模块主要职责**：
  - 封装对外的大模型能力（聊天、工具调用、向量化等）为标准化接口。
  - 对接阿里云 Qwen3.5-plus（后续如需接其它模型，也统一在该模块内扩展）。
  - 对上层业务模块（如 `livm-web-front`、`livm-web-admin` 等）提供清晰的 HTTP API 或内部 Service 调用能力。
- **非职责**：
  - 不直接处理具体业务领域逻辑（如任务管理、健康打卡等），仅提供“AI 能力服务”。

### 8.2 工程结构规划

- **父工程 `pom.xml`** 中新增一个子模块：

```xml
<modules>
    ...
    <module>livm-ai</module>
</modules>
```

- 新建目录结构（与现有模块对齐）：
  - `livm-ai/`
    - `pom.xml`
    - `src/main/java/...`
    - `src/main/resources/application.yml`

> 后续在 `livm-ai` 内部再按分层思想（controller / service / config / client 等）进行包划分。

### 8.3 `livm-ai` 模块 pom 设计

`livm-ai/pom.xml` 建议：

- 继承父工程的统一依赖管理。
- 引入 Spring Boot Web（或 WebFlux）与 Spring AI / DashScope 相关依赖。

示例（伪代码形式，实际版本号以父工程为准）：

```xml
<project>
    <parent>
        <groupId>xxx</groupId>
        <artifactId>livm</artifactId>
        <version>...</version>
    </parent>

    <artifactId>livm-ai</artifactId>
    <name>livm-ai</name>

    <dependencies>
        <!-- Web / WebFlux，按项目实际技术栈二选一或混用 -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>

        <!-- Spring AI 相关（示例） -->
        <dependency>
            <groupId>org.springframework.ai</groupId>
            <artifactId>spring-ai-bom</artifactId>
            <version>1.0.0-M5</version>
            <type>pom</type>
            <scope>import</scope>
        </dependency>
        <dependency>
            <groupId>org.springframework.ai</groupId>
            <artifactId>spring-ai-dashscope-spring-boot-starter</artifactId>
        </dependency>

        <!-- 其他：日志、测试等依赖按父工程规范补充 -->
    </dependencies>
</project>
```

> 如果最后选择阿里云 `spring-ai-alibaba-starter` 方案，只需将 DashScope Starter 换成 Alibaba Starter，并在本模块内统一配置即可。

### 8.4 包结构与类职责设计

建议在 `livm-ai` 中采用如下包结构（示例）：

- `com.livm.ai.config`
  - 放置 Spring AI / DashScope 相关配置类，如 `QwenChatConfig`。
- `com.livm.ai.controller`
  - 提供对外 REST API，如 `QwenChatController`。
- `com.livm.ai.service`
  - 编写 AI 能力的领域服务，如 `QwenChatService`，对 ChatClient 进行进一步封装。
- `com.livm.ai.model`
  - 放置请求 / 响应 DTO，如 `ChatRequest`、`ChatResponse`。
- `com.livm.ai.client`
  - 如后期对接多种模型或外部 AI 服务，可以在此放置底层客户端封装。

### 8.5 `application.yml` 与配置集中管理

- `livm-ai/src/main/resources/application.yml` 中配置 Spring AI 与 Qwen3.5-plus 相关内容（参照前文“配置文件设计”一节，仅将位置迁移到新模块）：

```yaml
spring:
  application:
    name: livm-ai

  ai:
    dashscope:
      api-key: ${LIVM_QWEN_API_KEY:dummy-placeholder}
      chat:
        options:
          model: qwen-3.5-plus
          temperature: 0.7
          top-p: 0.8
          max-tokens: 2000
```

- 如需根据环境区分配置，可以在根工程已有 Profile 约定下，增加 `application-dev.yml`、`application-prod.yml` 等文件，只在 `prod` 中使用真实配置。

### 8.6 与其他模块的调用关系

- **HTTP 网关方式**：
  - `livm-ai` 作为一个独立的 Spring Boot 应用，提供 HTTP 接口。
  - 其他模块（如前端网关 `livm-web-front`）通过 HTTP 调用 `/api/ai/...` 接口使用 AI 能力。
  - 优点：模块间解耦清晰，可以单独水平扩缩容 AI 服务。
  - 缺点：本地调试时需要启动多个服务。

- **同 JVM 内部依赖方式**（如当前所有模块最终打成一个应用）：
  - 统一打包时，将 `livm-ai` 作为依赖引入，暴露的 `controller` 会自动成为整体应用的一部分。
  - 其他模块可以直接依赖 `livm-ai` 提供的 `service` 层，或通过 HTTP 访问同一应用内的 `/api/ai/...`。

> 结合你当前工程结构（多个子模块，多数情况最终合并为一个 Spring Boot 应用），**推荐先采用“同 JVM 内部依赖”方式**：`livm-ai` 专注 AI 能力，其 REST 接口在同一个进程内对前端开放，后续如果要拆成独立服务再演进即可。

---

## 九、与现有架构的关系与注意点

- **不破坏现有架构**：
  - 新增的 Qwen 接口属于“能力扩展模块”，不改变现有业务模块的接口与数据结构。
  - 若未来将 AI 能力深度融入任务管理、健康追踪等模块，可以再按模块拆分专用 Service。

- **模块职责建议**：
  - 若 `livm-web-front` / `livm-web-admin` 目前承担对前端开放接口的职责，建议在其中新建 `ai` 相关包，如：
    - `controller.ai.QwenChatController`
    - `service.ai.QwenChatService`

- **安全性与成本控制**：
  - API Key 通过环境变量与配置文件注入，不写入仓库。
  - 建议在后续阶段增加：
    - 调用频次/并发数限制。
    - 日志中隐藏费用相关敏感信息。

---

## 十、下一步实施清单（供后续开发阶段使用）

1. **创建 `livm-ai` 模块**：在父 `pom.xml` 中增加 `<module>livm-ai</module>`，并在磁盘上创建对应目录与 `pom.xml`。
2. **锁定依赖方案**：在 `livm-ai/pom.xml` 中选定 Spring AI DashScope 或 Alibaba Starter 其中一种，并完成基础依赖配置。
3. **编写配置文件**：在 `livm-ai` 的 `application.yml` 中加入 `spring.ai.dashscope`（或 Alibaba 对应配置），并通过环境变量注入 `LIVM_QWEN_API_KEY`。
4. **实现配置类与 ChatClient Bean**：在 `com.livm.ai.config` 包中创建 `QwenChatConfig`，配置 System Prompt、必要的 Memory 等。
5. **实现接口层与服务层**：在 `com.livm.ai.controller` 中创建 `QwenChatController`，在 `com.livm.ai.service` 中创建 `QwenChatService`，完成 `/api/ai/chat` 与 `/api/ai/chat/stream` 两个接口的实现。
6. **与前端 / 其他模块联通**：根据当前部署方式，选择 HTTP 调用或内部依赖方式，让 `livm-web-front` / `livm-web-admin` 能够使用 `livm-ai` 提供的能力。
7. **完成本地联调测试**：通过 Postman / curl 验证普通与流式接口均可正常调用 Qwen3.5-plus，并在日志中确认无敏感信息泄露。

> 本文档完成后，可以直接以 `livm-ai` 为单位进行开发与测试，后续如需新增“向量检索”、“知识库”、“工具调用”等 AI 能力，也都优先在该模块中扩展，再对外暴露统一接口。

