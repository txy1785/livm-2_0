package com.yct.livm.ai.controller;

import com.yct.livm.ai.model.ChatRequest;
import com.yct.livm.ai.model.ChatResponse;
import com.yct.livm.ai.memory.AiChatMemoryStore;
import com.yct.livm.ai.tool.ScheduleAiTools;
import com.yct.livm.common.model.vo.Result;
import lombok.RequiredArgsConstructor;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.UUID;

/**
 * LIVM 前端专用：AI 智能创建日程对话接口
 *
 * 约定：
 * - 路由：POST /api/front/ai/chat
 * - 请求体：沿用 ChatRequest（message/sessionId/scene）
 * - 响应：统一返回 Result<ChatResponse>，其中 reply 为大模型回复（可能是普通文本，也可能是工具返回的 JSON 字符串）
 */
@RestController
@RequestMapping("/front/ai")
@RequiredArgsConstructor
public class AiChatController {

    private final ChatClient qwenChatClient;
    private final ScheduleAiTools scheduleAiTools;
    private final AiChatMemoryStore memoryStore;

    /**
     * 与 LIVM 生活助手进行对话：
     * - 识别创建日程意图；
     * - 在需要时调用 prepareScheduleDraft 工具；
     * - 工具返回 JSON 时，模型需按 System Prompt 要求“原样输出”该 JSON。
     */
    @PostMapping("/chat")
    public Result<ChatResponse> chat(@RequestBody ChatRequest request) {
        long start = System.currentTimeMillis();
        String userMessage = request != null ? request.getMessage() : null;
        if (!StringUtils.hasText(userMessage)) {
            return Result.success(ChatResponse.builder()
                    .reply("请先输入想要咨询或创建的日程内容，例如：\"帮我创建一个明天下午三点到四点的健身计划\"。")
                    .sessionId(getOrCreateSessionId(request))
                    .latency(System.currentTimeMillis() - start)
                    .build());
        }

        String sessionId = getOrCreateSessionId(request);

        LocalDate today = LocalDate.now();
        String todayStr = today.toString();

        String systemPrompt = """
                你是 LIVM（Life Manager）生活助手，负责帮助用户管理日程和个人生活安排，请使用简体中文与用户对话。
                今天的日期是 %s，请在理解用户说的“今天、明天、后天、本周六”等相对时间时，基于这个日期进行推算，并最终转换成具体的 YYYY-MM-DD 日期。
                
                工作流要求：
                1. 当用户的需求与“创建日程、安排计划、预约时间”等相关时，识别为【创建日程】意图。
                2. 如果用户给出的信息不完整（缺少标题、日期、开始时间或结束时间），请用简短的问题主动向用户确认或补充这些信息，并在【同一轮回复中】完成所有必要的确认。
                3. 当用户在当前这条消息中已经明确表达了“帮我创建/帮我安排/帮我预约”等意图时，可以视为用户已经同意创建，不需要再单独等待下一条“确认创建”的回复。
                4. 当你向用户举例说明时间段时（例如：“比如：09:00 开始，持续 1 小时”），如果用户仅回复“可以/好的/行/就按你说的”等明确表示接受示例的回复，你应当视为用户同意使用你举例中的时间段，直接使用该时间作为 startTime 和 endTime（或者在必要时再简单复述一遍即将使用的时间后生成草稿）。
                5. 一旦你已经在当前轮次收集到完整的 title、scheduleDate、startTime、endTime，就应当立刻调用工具 prepareScheduleDraft 生成日程草稿。
                
                最高指令（必须严格遵守）：
                - 当你调用工具 prepareScheduleDraft 后，工具会返回一个 JSON 字符串。
                - 在这种情况下，你必须【只输出】该 JSON 字符串，不能在 JSON 前后添加任何说明、标点或 Markdown 格式。
                - 例如不能输出“好的，为你生成如下草稿：{...}”，必须只输出：{"action":"SHOW_SCHEDULE_CARD",...}
                
                普通聊天要求：
                - 如果用户只是闲聊或提问与日程创建无关的问题，则正常回答，不要调用任何工具。
                """.formatted(todayStr);

        String history = memoryStore.formatHistory(sessionId);
        String userPrompt = history.isBlank()
                ? userMessage
                : """
                以下是本会话的对话历史（供你理解上下文）：
                %s

                当前用户消息：%s
                """.formatted(history, userMessage);

        String content = qwenChatClient
                .prompt()
                .system(systemPrompt)
                .user(userPrompt)
                // 绑定日程草稿工具，供大模型在合适时调用
                .tools(scheduleAiTools)
                .call()
                .content();

        memoryStore.appendTurn(sessionId, userMessage, content);
        long cost = System.currentTimeMillis() - start;

        return Result.success(ChatResponse.builder()
                .reply(content)
                .sessionId(sessionId)
                .latency(cost)
                .build());
    }

    private String getOrCreateSessionId(ChatRequest request) {
        String sessionId = request != null ? request.getSessionId() : null;
        return StringUtils.hasText(sessionId) ? sessionId : UUID.randomUUID().toString();
    }
}

