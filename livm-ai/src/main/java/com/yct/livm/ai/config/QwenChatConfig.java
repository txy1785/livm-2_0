package com.yct.livm.ai.config;

import org.springframework.ai.chat.client.ChatClient;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class QwenChatConfig {

    /**
     * 基于 Spring AI ChatClient.Builder 构建默认聊天客户端
     * 说明：ChatClient.Builder 由 spring-ai-starter-model-openai 自动配置提供
     */
    @Bean
    public ChatClient qwenChatClient(ChatClient.Builder builder) {
        return builder
                .defaultSystem("你是一个帮助用户管理生活、学习与健康的智能助手，请用简洁清晰的中文回答。")
                .build();
    }
}

