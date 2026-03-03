package com.yct.livm.ai.model;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class ChatResponse {

    /**
     * 大模型回复内容
     */
    private String reply;

    /**
     * 会话 ID
     */
    private String sessionId;

    /**
     * 请求耗时（毫秒）
     */
    private Long latency;
}

