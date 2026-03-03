package com.yct.livm.ai.model;

import lombok.Data;

@Data
public class ChatRequest {

    /**
     * 用户输入内容
     */
    private String message;

    /**
     * 会话 ID，预留用于多轮对话与记忆
     */
    private String sessionId;

    /**
     * 业务场景（如 daily_plan, study_help 等），便于后续做差异化提示词
     */
    private String scene;
}

