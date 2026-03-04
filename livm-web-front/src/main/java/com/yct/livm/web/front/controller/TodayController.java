package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.model.vo.TodayOverviewVO;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.ITodayService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 今日概览控制器
 */
@Tag(name = "今日概览", description = "今日概览相关接口")
@RestController
@RequestMapping("/front/today")
@RequiredArgsConstructor
public class TodayController {

    private final ITodayService todayService;

    /**
     * 获取今日概览
     */
    @Operation(summary = "获取今日概览", description = "获取今日待办、日程、逾期等聚合数据")
    @GetMapping("/overview")
    public Result<TodayOverviewVO> getOverview() {
        Long userId = SecurityUtils.requireCurrentUserId();
        TodayOverviewVO overview = todayService.getTodayOverview(userId);
        return Result.success(overview);
    }
}

