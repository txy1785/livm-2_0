package com.yct.livm.ai.tool;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yct.livm.ai.model.AiCardResponse;
import com.yct.livm.ai.model.TaskDraftData;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.TodayTaskVO;
import com.yct.livm.web.front.service.ITaskService;
import lombok.RequiredArgsConstructor;
import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

/**
 * AI 工具：任务相关能力（创建任务、查询任务、更新任务等）。
 *
 * 重要约束：
 * - 不做用户身份 / 权限校验（由 Controller 层注入用户 ID）；
 * - 仅调用 service 层完成必要查询或更新，并返回前端可识别的结构。
 */
@Component
@RequiredArgsConstructor
public class TaskAiTools {

    private final ITaskService taskService;

    /**
     * ThreadLocal 保存当前请求的用户 ID。
     * 由 Controller 在调用工具前注入。
     */
    private static final InheritableThreadLocal<Long> USER_ID_CONTEXT = new InheritableThreadLocal<>();

    /**
     * 透传给工具的用户ID（由模型在调用工具时传入），避免异步线程丢失 ThreadLocal。
     */
    private static final InheritableThreadLocal<Long> TOOL_USER_ID_CONTEXT = new InheritableThreadLocal<>();

    /**
     * 设置用户 ID（由 Controller 调用）。
     */
    public static void setUserId(Long userId) {
        USER_ID_CONTEXT.set(userId);
    }

    /**
     * 获取当前用户 ID。
     */
    private static Long getUserId() {
        Long toolUserId = TOOL_USER_ID_CONTEXT.get();
        return toolUserId != null ? toolUserId : USER_ID_CONTEXT.get();
    }

    /**
     * 清理用户 ID（由 Controller 调用）。
     */
    public static void clearUserId() {
        USER_ID_CONTEXT.remove();
    }

    /**
     * 创建任务草稿
     */
    @Tool(name = "prepareTaskDraft", description = "根据用户自然语言生成创建任务的草稿数据")
    public AiCardResponse<TaskDraftData> prepareTaskDraft(
            @ToolParam(description = "任务名称") String taskName,
            @ToolParam(description = "任务描述") String taskDesc,
            @ToolParam(description = "任务类型：1-日常，2-工作，3-学习") Integer taskType,
            @ToolParam(description = "优先级：1-高，2-中，3-低") Integer priority,
            @ToolParam(description = "截止时间，格式为 YYYY-MM-DDTHH:mm:ss") String deadline
    ) {
        TaskDraftData data = TaskDraftData.builder()
                .taskName(taskName != null ? taskName : "")
                .taskDesc(taskDesc != null ? taskDesc : "")
                .taskType(taskType)
                .priority(priority)
                .deadline(deadline != null ? deadline : "")
                .today(false)
                .build();
        return new AiCardResponse<>("SHOW_TASK_CREATE_CARD", data);
    }

    /**
     * 创建今日待办任务草稿
     */
    @Tool(name = "prepareTodayTaskDraft", description = "根据用户自然语言生成创建今日待办任务的草稿数据")
    public AiCardResponse<TaskDraftData> prepareTodayTaskDraft(
            @ToolParam(description = "任务名称") String taskName,
            @ToolParam(description = "任务描述") String taskDesc,
            @ToolParam(description = "任务类型：1-日常，2-工作，3-学习") Integer taskType,
            @ToolParam(description = "优先级：1-高，2-中，3-低") Integer priority
    ) {
        String todayEnd = LocalDate.now().atTime(LocalTime.MAX).toString();
        TaskDraftData data = TaskDraftData.builder()
                .taskName(taskName != null ? taskName : "")
                .taskDesc(taskDesc != null ? taskDesc : "")
                .taskType(taskType)
                .priority(priority)
                .deadline(todayEnd)
                .today(true)
                .build();
        return new AiCardResponse<>("SHOW_TODAY_TASK_CREATE_CARD", data);
    }

    /**
     * 查看所有任务（含已完成、待办、逾期）
     */
    @Tool(name = "listAllTasks", description = "查看当前用户的全部任务（含已完成、待办、逾期）")
    public AiCardResponse<List<Task>> listAllTasks(
            @ToolParam(description = "用户ID(必填)") Long userId
    ) {
        TOOL_USER_ID_CONTEXT.set(userId);
        Long resolvedUserId = getUserId();
        List<Task> tasks = resolvedUserId != null ? taskService.listByUserId(resolvedUserId) : List.of();
        TOOL_USER_ID_CONTEXT.remove();
        return new AiCardResponse<>("SHOW_ALL_TASKS", tasks);
    }

    /**
     * 将任务设为今日待办
     */
    @Tool(name = "setTaskAsToday", description = "将指定任务设为今日待办")
    public AiCardResponse<Boolean> setTaskAsToday(
            @ToolParam(description = "任务ID") Long taskId,
            @ToolParam(description = "用户ID(必填)") Long userId
    ) {
        TOOL_USER_ID_CONTEXT.set(userId);
        Long resolvedUserId = getUserId();
        boolean success = resolvedUserId != null && taskId != null && taskService.setTaskAsToday(taskId, resolvedUserId);
        TOOL_USER_ID_CONTEXT.remove();
        return new AiCardResponse<>("TASK_SET_TODAY_RESULT", success);
    }

    /**
     * 修改任务截止时间
     */
    @Tool(name = "updateTaskDeadline", description = "修改指定任务的截止时间")
    public AiCardResponse<Boolean> updateTaskDeadline(
            @ToolParam(description = "任务ID") Long taskId,
            @ToolParam(description = "新的截止时间，格式为 YYYY-MM-DDTHH:mm:ss，可为空") String deadline,
            @ToolParam(description = "用户ID(必填)") Long userId
    ) {
        TOOL_USER_ID_CONTEXT.set(userId);
        Long resolvedUserId = getUserId();
        LocalDateTime deadlineTime = null;
        if (deadline != null && !deadline.isBlank()) {
            try {
                deadlineTime = LocalDateTime.parse(deadline);
            } catch (Exception e) {
                TOOL_USER_ID_CONTEXT.remove();
                return new AiCardResponse<>("TASK_UPDATE_DEADLINE_RESULT", false);
            }
        }
        boolean success = resolvedUserId != null && taskId != null && taskService.updateTaskEndTime(taskId, deadlineTime, resolvedUserId);
        TOOL_USER_ID_CONTEXT.remove();
        return new AiCardResponse<>("TASK_UPDATE_DEADLINE_RESULT", success);
    }

    /**
     * 查看逾期任务
     */
    @Tool(name = "listOverdueTasks", description = "查看当前用户的逾期任务")
    public AiCardResponse<List<Task>> listOverdueTasks(
            @ToolParam(description = "用户ID(必填)") Long userId
    ) {
        TOOL_USER_ID_CONTEXT.set(userId);
        Long resolvedUserId = getUserId();
        if (resolvedUserId == null) {
            TOOL_USER_ID_CONTEXT.remove();
            return new AiCardResponse<>("SHOW_OVERDUE_TASKS", List.of());
        }
        LocalDateTime now = LocalDateTime.now();
        LambdaQueryWrapper<Task> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Task::getUserId, resolvedUserId)
                .eq(Task::getDelFlag, 0)
                .lt(Task::getDeadline, now)
                .ne(Task::getStatus, 2)
                .orderByAsc(Task::getDeadline);
        List<Task> tasks = taskService.list(wrapper);
        TOOL_USER_ID_CONTEXT.remove();
        return new AiCardResponse<>("SHOW_OVERDUE_TASKS", tasks);
    }

    /**
     * 查看今日待办任务
     */
    @Tool(name = "listTodayTasks", description = "查看当前用户的今日待办任务")
    public AiCardResponse<List<TodayTaskVO>> listTodayTasks(
            @ToolParam(description = "用户ID(必填)") Long userId
    ) {
        TOOL_USER_ID_CONTEXT.set(userId);
        Long resolvedUserId = getUserId();
        List<TodayTaskVO> tasks = resolvedUserId != null ? taskService.getTodayTasks(resolvedUserId) : List.of();
        TOOL_USER_ID_CONTEXT.remove();
        return new AiCardResponse<>("SHOW_TODAY_TASKS", tasks);
    }
}
