package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.vo.DashboardSummaryVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IDashboardService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * @Author: Gx
 * @Date: 2026/1/23 - 01 - 23 - 17:24
 * @Description:
 */
@RestController
@RequestMapping("/front/dashboard")
public class DashboardController {

    @Autowired
    private IDashboardService dashboardService;

    /**
     * 获取仪表盘汇总数据
     */
    @GetMapping("/summary")
    public Result<DashboardSummaryVO> getSummary() {
        Long userId = SecurityUtils.requireCurrentUserId();
        DashboardSummaryVO summary = dashboardService.getSummary(userId);
        return Result.success(summary);
    }
}