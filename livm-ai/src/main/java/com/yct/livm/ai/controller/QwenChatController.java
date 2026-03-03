package com.yct.livm.ai.controller;

import com.yct.livm.ai.model.ChatRequest;
import com.yct.livm.ai.model.ChatResponse;
import com.yct.livm.ai.service.QwenChatService;
import lombok.RequiredArgsConstructor;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import reactor.core.publisher.Flux;

/**
 * 基于 Spring AI + Qwen3.5-plus 的聊天接口
 * 包含：
 *  - 普通聊天（一次性返回完整内容）
 *  - 流式聊天（Server-Sent Events，逐步返回内容片段）
 */
@RestController
@RequestMapping("/api/ai")
@RequiredArgsConstructor
public class QwenChatController {

    private final QwenChatService qwenChatService;
    private final ChatClient qwenChatClient;

    /**
     * 普通聊天接口，便于快速调试与集成
     */
    @PostMapping("/chat")
    public ChatResponse chat(@RequestBody ChatRequest request) {
        return qwenChatService.chat(request);
    }

    /**
     * 流式聊天接口：通过 text/event-stream 返回片段内容
     * 注意：需要前端使用 EventSource 或自定义 SSE 客户端进行消费
     */
    @PostMapping(value = "/chat/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public Flux<String> chatStream(@RequestBody ChatRequest request) {
        return qwenChatClient
                .prompt(request.getMessage())
                .stream()
                .content();
    }
}

