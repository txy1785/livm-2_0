package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.ITaskService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.PrintWriter;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

/**
 * 数据导出/导入Controller
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Tag(name = "数据导入导出", description = "数据导入导出相关接口")
@RestController
@RequestMapping("/front/export")
public class ExportController {

    @Autowired
    private ITaskService taskService;

    /**
     * 导出任务为CSV
     */
    @Operation(summary = "导出任务为CSV", description = "导出当前用户的任务数据为CSV格式")
    @GetMapping("/tasks/csv")
    public void exportTasksToCsv(HttpServletResponse response) throws IOException {
        Long userId = SecurityUtils.requireCurrentUserId();

        // 获取所有任务（不分页）
        List<Task> tasks = taskService.listByUserId(userId);

        // 设置响应头
        String fileName = "tasks_" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd_HHmmss")) + ".csv";
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=" + URLEncoder.encode(fileName, StandardCharsets.UTF_8));

        // 写入CSV
        PrintWriter writer = response.getWriter();
        // BOM for Excel UTF-8 support
        writer.write('\ufeff');
        // CSV Header
        writer.println("任务名称,任务描述,任务类型,优先级,状态,开始时间,结束时间,创建时间");

        // CSV Data
        for (Task task : tasks) {
            writer.println(String.format("%s,%s,%s,%s,%s,%s,%s,%s",
                    escapeCsv(task.getTaskName()),
                    escapeCsv(task.getTaskDesc()),
                    getTaskTypeName(task.getTaskType()),
                    getPriorityName(task.getPriority()),
                    getStatusName(task.getStatus()),
                    formatDateTime(task.getStartTime()),
                    formatDateTime(task.getEndTime()),
                    formatDateTime(task.getCreateTime())
            ));
        }

        writer.flush();
        writer.close();
    }

    /**
     * 导入任务CSV
     */
    @Operation(summary = "导入任务CSV", description = "从CSV文件导入任务数据")
    @PostMapping("/tasks/csv/import")
    public Result<Integer> importTasksFromCsv(@RequestParam("file") MultipartFile file) {
        // TODO: 实现CSV导入逻辑
        return Result.success(0);
    }

    private String escapeCsv(String value) {
        if (value == null) return "";
        // CSV转义：如果包含逗号、引号或换行，需要用引号包裹，并转义引号
        if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
            return "\"" + value.replace("\"", "\"\"") + "\"";
        }
        return value;
    }

    private String getTaskTypeName(Integer type) {
        if (type == null) return "";
        switch (type) {
            case 1: return "日常";
            case 2: return "工作";
            case 3: return "学习";
            default: return "";
        }
    }

    private String getPriorityName(Integer priority) {
        if (priority == null) return "";
        switch (priority) {
            case 1: return "高";
            case 2: return "中";
            case 3: return "低";
            default: return "";
        }
    }

    private String getStatusName(Integer status) {
        if (status == null) return "";
        switch (status) {
            case 0: return "待办";
            case 1: return "进行中";
            case 2: return "已完成";
            default: return "";
        }
    }

    private String formatDateTime(LocalDateTime dateTime) {
        if (dateTime == null) return "";
        return dateTime.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
    }
}
