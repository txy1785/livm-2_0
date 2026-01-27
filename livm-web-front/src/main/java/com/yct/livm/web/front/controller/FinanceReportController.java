package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IFinanceRecordService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;

/**
 * @Author: Gx
 * @Date: 2026/1/27 - 01 - 27 - 14:14
 * @Description: 财务报表Controller
 */
@RestController
@RequestMapping("/front/finance/reports")
public class FinanceReportController {

    @Autowired
    private IFinanceRecordService recordService;

    /**
     * 获取仪表盘汇总数据
     *
     * 为什么提供汇总接口？
     * - 前端仪表盘需要多个统计数据
     * - 一次请求获取所有数据，减少请求次数
     * - 提高前端加载速度
     */
    @GetMapping("/summary")
    public Result<Map<String, Object>> getSummary(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        // 如果没有指定日期，默认使用本月
        if (startDate == null) {
            startDate = LocalDate.now().withDayOfMonth(1);  // 本月第一天
        }
        if (endDate == null) {
            endDate = LocalDate.now();  // 今天
        }

        // 统计收入总额
        BigDecimal incomeTotal = recordService.sumAmount(userId, 1, startDate, endDate);
        if (incomeTotal == null) {
            incomeTotal = BigDecimal.ZERO;
        }

        // 统计支出总额
        BigDecimal expenseTotal = recordService.sumAmount(userId, 2, startDate, endDate);
        if (expenseTotal == null) {
            expenseTotal = BigDecimal.ZERO;
        }

        // 计算结余
        BigDecimal balance = incomeTotal.subtract(expenseTotal);

        // 按分类统计收入
        Map<Long, BigDecimal> incomeByCategory = recordService.sumAmountByCategory(
                userId, 1, startDate, endDate
        );

        // 按分类统计支出
        Map<Long, BigDecimal> expenseByCategory = recordService.sumAmountByCategory(
                userId, 2, startDate, endDate
        );

        // 组装返回数据
        Map<String, Object> result = new HashMap<>();
        result.put("incomeTotal", incomeTotal);
        result.put("expenseTotal", expenseTotal);
        result.put("balance", balance);
        result.put("incomeByCategory", incomeByCategory);
        result.put("expenseByCategory", expenseByCategory);
        result.put("startDate", startDate);
        result.put("endDate", endDate);

        return Result.success(result);
    }

    /**
     * 获取月度收支趋势
     *
     * 为什么返回 Map？
     * - Map<月份, 金额> 便于前端绘制折线图
     * - 前端可以使用 ECharts 等图表库展示
     */
    @GetMapping("/monthly-trend")
    public Result<Map<String, BigDecimal>> getMonthlyTrend(
            @RequestParam Integer recordType,
            @RequestParam Integer year
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Map<String, BigDecimal> trend = new HashMap<>();

        // 遍历12个月，统计每月的金额
        for (int month = 1; month <= 12; month++) {
            LocalDate startDate = LocalDate.of(year, month, 1);
            LocalDate endDate = startDate.withDayOfMonth(startDate.lengthOfMonth());  // 本月最后一天

            BigDecimal amount = recordService.sumAmount(userId, recordType, startDate, endDate);
            if (amount == null) {
                amount = BigDecimal.ZERO;
            }

            trend.put(String.format("%02d", month), amount);  // "01", "02", ..., "12"
        }

        return Result.success(trend);
    }
}
