package com.yct.livm.ai.controller;

import com.yct.livm.ai.constants.SystemConstants;
import com.yct.livm.ai.model.ChatRequest;
import com.yct.livm.ai.model.ChatResponse;
import com.yct.livm.ai.memory.AiChatMemoryStore;
import com.yct.livm.ai.tool.FinanceAiTools;
import com.yct.livm.ai.tool.ScheduleAiTools;
import com.yct.livm.ai.tool.TaskAiTools;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import lombok.RequiredArgsConstructor;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.http.MediaType;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import reactor.core.publisher.Flux;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.UUID;

/**
 * LIVM 前端专用：AI 智能助手对话接口
 *
 * 约定：
 * - 路由：POST /api/front/ai/chat
 * - 请求体：沿用 ChatRequest（message/sessionId/scene）
 * - 响应：统一返回 Result<ChatResponse>，其中 reply 为大模型回复（可能是普通文本，也可能是工具返回的 JSON 字符串）
 * 
 * 支持功能：
 * - 日程助手：创建日程
 * - 财务助手：记录收支
 */
@RestController
@RequestMapping("/front/ai")
@RequiredArgsConstructor
public class AiChatController {

    private final ChatClient qwenChatClient;
    private final ScheduleAiTools scheduleAiTools;
    private final FinanceAiTools financeAiTools;
    private final TaskAiTools taskAiTools;
    private final AiChatMemoryStore memoryStore;

    /**
     * 与 LIVM 生活助手进行对话：
     * - 识别创建日程意图，调用 prepareScheduleDraft 工具；
     * - 识别财务记录意图，调用 prepareFinanceRecordDraft 工具；
     * - 工具返回 JSON 时，模型需按 System Prompt 要求"原样输出"该 JSON。
     */
    @PostMapping("/chat")
    public Result<ChatResponse> chat(@RequestBody ChatRequest request) {
        long start = System.currentTimeMillis();
        String userMessage = request != null ? request.getMessage() : null;
        if (!StringUtils.hasText(userMessage)) {
            return Result.success(ChatResponse.builder()
                    .reply("请先输入想要咨询或创建的内容，例如：\"帮我创建一个明天下午三点到四点的健身计划\" 或 \"我今天午饭花了10块钱\"。")
                    .sessionId(getOrCreateSessionId(request))
                    .latency(System.currentTimeMillis() - start)
                    .build());
        }

        // 获取当前用户ID并注入到工具上下文
        Long userId = SecurityUtils.requireCurrentUserId();
        System.out.println("[AI] chat userId=" + userId + ", sessionId=" + (request != null ? request.getSessionId() : null) + ", message=" + userMessage);
        FinanceAiTools.setUserId(userId);
        TaskAiTools.setUserId(userId);
        TaskAiTools.setUserId(userId);

        try {
            String sessionId = getOrCreateSessionId(request);
            PromptContext promptContext = buildPromptContext(request, sessionId, userId);

            String content = qwenChatClient
                    .prompt()
                    .system(promptContext.systemPrompt())
                    .user(promptContext.userPrompt())
                    // 绑定多个工具，供大模型在合适时调用
                    .tools(scheduleAiTools, financeAiTools, taskAiTools)
                    .call()
                    .content();

            memoryStore.appendTurn(sessionId, userMessage, content);
            long cost = System.currentTimeMillis() - start;

            return Result.success(ChatResponse.builder()
                    .reply(content)
                    .sessionId(sessionId)
                    .latency(cost)
                    .build());
        } finally {
            // 清理用户ID上下文，避免内存泄漏
            FinanceAiTools.clearUserId();
            TaskAiTools.clearUserId();
        }
    }

    /**
     * 流式聊天接口：SSE 持续推送增量文本，供前端逐步渲染。
     */
    @PostMapping(value = "/chat/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public Flux<String> chatStream(@RequestBody ChatRequest request) {
        String userMessage = request != null ? request.getMessage() : null;
        if (!StringUtils.hasText(userMessage)) {
            return Flux.just("请先输入想要咨询或创建的内容，例如：\"帮我创建一个明天下午三点到四点的健身计划\" 或 \"我今天午饭花了10块钱\"。");
        }

        Long userId = SecurityUtils.requireCurrentUserId();
        System.out.println("[AI] stream userId=" + userId + ", sessionId=" + (request != null ? request.getSessionId() : null) + ", message=" + userMessage);
        FinanceAiTools.setUserId(userId);

        String sessionId = getOrCreateSessionId(request);
        PromptContext promptContext = buildPromptContext(request, sessionId, userId);
        StringBuilder fullReply = new StringBuilder();

        return qwenChatClient
                .prompt()
                .system(promptContext.systemPrompt())
                .user(promptContext.userPrompt())
                .tools(scheduleAiTools, financeAiTools, taskAiTools)
                .stream()
                .content()
                .doOnNext(chunk -> {
                    if (chunk != null) {
                        fullReply.append(chunk);
                    }
                })
                .doOnComplete(() -> memoryStore.appendTurn(sessionId, userMessage, fullReply.toString()))
                .doFinally(signalType -> {
                    FinanceAiTools.clearUserId();
                    TaskAiTools.clearUserId();
                });
    }

    private PromptContext buildPromptContext(ChatRequest request, String sessionId, Long userId) {
        LocalDate today = LocalDate.now();
        String todayStr = today.toString();
        LocalDateTime now = LocalDateTime.now();
        String nowStr = now.toString();

        String systemPrompt = SystemConstants.SYSTEM_PROMPT.formatted(todayStr, nowStr, userId);
        String userMessage = request != null ? request.getMessage() : null;

        String history = memoryStore.formatHistory(sessionId);
        String userPrompt = history.isBlank()
                ? userMessage
                : """
                以下是本会话的对话历史（供你理解上下文）：
                %s

                当前用户消息：%s
                """.formatted(history, userMessage);

        return new PromptContext(systemPrompt, userPrompt);
    }

    private String getOrCreateSessionId(ChatRequest request) {
        String sessionId = request != null ? request.getSessionId() : null;
        return StringUtils.hasText(sessionId) ? sessionId : UUID.randomUUID().toString();
    }

    private record PromptContext(String systemPrompt, String userPrompt) {
    }
}

