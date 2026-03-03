package com.yct.livm.ai.memory;

import org.springframework.stereotype.Component;

import java.util.ArrayDeque;
import java.util.Deque;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 轻量级对话记忆（In-Memory）。
 *
 * 说明：
 * - 以 sessionId 作为会话维度保存最近若干轮对话；
 * - 只用于提升多轮对话体验（上下文衔接），不参与任何鉴权与写库操作；
 * - 进程重启后记忆会丢失（符合零信任：不长期持久化敏感对话）。
 */
@Component
public class AiChatMemoryStore {

    private static final int MAX_TURNS = 20; // 最多保留 20 轮（40 条 message）

    private final Map<String, Deque<Turn>> store = new ConcurrentHashMap<>();

    public void appendTurn(String sessionId, String userMessage, String assistantMessage) {
        if (sessionId == null || sessionId.isBlank()) {
            return;
        }
        Deque<Turn> deque = store.computeIfAbsent(sessionId, k -> new ArrayDeque<>());
        synchronized (deque) {
            deque.addLast(new Turn(userMessage, assistantMessage));
            while (deque.size() > MAX_TURNS) {
                deque.removeFirst();
            }
        }
    }

    public String formatHistory(String sessionId) {
        if (sessionId == null || sessionId.isBlank()) {
            return "";
        }
        Deque<Turn> deque = store.get(sessionId);
        if (deque == null || deque.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        synchronized (deque) {
            for (Turn t : deque) {
                sb.append("用户：").append(t.user()).append("\n");
                sb.append("助手：").append(t.assistant()).append("\n");
            }
        }
        return sb.toString().trim();
    }

    public record Turn(String user, String assistant) {
    }
}

