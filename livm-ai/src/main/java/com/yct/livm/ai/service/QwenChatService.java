package com.yct.livm.ai.service;

import com.yct.livm.ai.model.ChatRequest;
import com.yct.livm.ai.model.ChatResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class QwenChatService {

    private final ChatClient qwenChatClient;

    public ChatResponse chat(ChatRequest request) {
        long start = System.currentTimeMillis();

        String content = qwenChatClient
                .prompt(request.getMessage())
                .call()
                .content();

        long cost = System.currentTimeMillis() - start;
        return ChatResponse.builder()
                .reply(content)
                .sessionId(request.getSessionId())
                .latency(cost)
                .build();
    }
}

