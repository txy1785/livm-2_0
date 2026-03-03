package com.yct.livm.ai.tool;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

/**
 * AI 工具：用于根据解析出的日程信息，生成前端可识别的“日程草稿”JSON 指令。
 *
 * 重要约束：
 * - 不进行任何数据库读写操作；
 * - 不做用户身份 / 权限校验；
 * - 仅根据入参组装 JSON 字符串，供前端渲染确认卡片。
 */
@Component
public class ScheduleAiTools {

    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();

    /**
     * 准备日程草稿：将解析出的日程字段包装为固定结构的 JSON 字符串。
     *
     * 返回示例：
     * {"action":"SHOW_SCHEDULE_CARD","data":{"title":"力量训练","scheduleDate":"2026-03-04","startTime":"15:00","endTime":"16:00"}}
     */
    @Tool(name = "prepareScheduleDraft", description = "根据用户的自然语言请求生成日程确认卡片所需的草稿数据")
    public String prepareScheduleDraft(
            @ToolParam(description = "日程标题") String title,
            @ToolParam(description = "日程日期，格式为 YYYY-MM-DD") String scheduleDate,
            @ToolParam(description = "开始时间，例如 09:00 或 09:00:00") String startTime,
            @ToolParam(description = "结束时间，例如 10:00 或 10:00:00") String endTime
    ) {

        Map<String, Object> root = new HashMap<>(2);
        root.put("action", "SHOW_SCHEDULE_CARD");

        Map<String, Object> data = new HashMap<>(4);
        data.put("title", title);
        data.put("scheduleDate", scheduleDate);
        data.put("startTime", startTime);
        data.put("endTime", endTime);

        root.put("data", data);

        try {
            return OBJECT_MAPPER.writeValueAsString(root);
        } catch (JsonProcessingException e) {
            // 理论上不会频繁发生，如发生则返回一个可被前端正常展示的错误信息
            return """
                    {"action":"SHOW_SCHEDULE_CARD","data":{"title":"解析失败","scheduleDate":"","startTime":"","endTime":""}}
                    """;
        }
    }
}

