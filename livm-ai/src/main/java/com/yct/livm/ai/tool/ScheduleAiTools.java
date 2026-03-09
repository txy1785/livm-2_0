package com.yct.livm.ai.tool;

import com.yct.livm.ai.model.AiCardResponse;
import com.yct.livm.ai.model.ScheduleDraftData;
import com.yct.livm.common.model.pojo.Schedule;
import com.yct.livm.web.front.service.IScheduleService;
import lombok.RequiredArgsConstructor;
import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.data.convert.ReadingConverter;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * AI 工具：用于根据解析出的日程信息，生成前端可识别的"日程草稿"指令对象。
 *
 * 重要约束：
 * - 不进行任何数据库读写操作；
 * - 不做用户身份 / 权限校验；
 * - 仅根据入参组装对象，供前端渲染确认卡片。
 */
@Component
@RequiredArgsConstructor
public class ScheduleAiTools {


    private final IScheduleService scheduleService;

    /**
     * 准备日程草稿：将解析出的日程字段包装为固定结构的指令对象。
     */
    @Tool(name = "prepareScheduleDraft", description = "根据用户的自然语言请求生成日程确认卡片所需的草稿数据")
    public AiCardResponse<ScheduleDraftData> prepareScheduleDraft(
            @ToolParam(description = "日程标题") String title,
            @ToolParam(description = "日程日期，格式为 YYYY-MM-DD") String scheduleDate,
            @ToolParam(description = "开始时间，例如 09:00 或 09:00:00") String startTime,
            @ToolParam(description = "结束时间，例如 10:00 或 10:00:00") String endTime
    ) {
        ScheduleDraftData data = new ScheduleDraftData(
                title != null ? title : "",
                scheduleDate != null ? scheduleDate : "",
                startTime != null ? startTime : "",
                endTime != null ? endTime : ""
        );
        return new AiCardResponse<>("SHOW_SCHEDULE_CARD", data);
    }

    @Tool(name = "listScheduleDraft", description = "根据用户的自然语言请求查看用户日程")
    public AiCardResponse<List<Schedule>> listScheduleDraft() {
        List<Schedule> list = scheduleService.list();
        return new AiCardResponse<>("SHOW_ALL_SCHEDULE", list);
    }
}
