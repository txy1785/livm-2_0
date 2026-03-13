package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.HabitCreateDTO;
import com.yct.livm.common.model.dto.HabitUpdateDTO;
import com.yct.livm.common.model.vo.HabitCheckinOverviewVO;
import com.yct.livm.common.model.vo.HabitStatsVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IHabitService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯打卡Controller
 */
@RestController
@RequestMapping("/front/habits")
public class HabitController {

    // 健康记录，后续又需要就启用


    @Autowired
    private IHabitService habitService;

    /**
     * 习惯打卡概览
     */
    @GetMapping("/overview")
    public Result<HabitCheckinOverviewVO> getOverview() {
        Long userId = SecurityUtils.requireCurrentUserId();
        HabitCheckinOverviewVO overview = habitService.getHabitOverview(userId);
        return Result.success(overview);
    }

    /**
     * 创建习惯
     */
    @PostMapping
    public Result<Long> createHabit(@Valid @RequestBody HabitCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Long id = habitService.createHabit(dto, userId);
        return Result.success(id);
    }

    /**
     * 更新习惯
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateHabit(@PathVariable Long id, @Valid @RequestBody HabitUpdateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        dto.setId(id);
        boolean success = habitService.updateHabit(dto, userId);
        return Result.success(success);
    }

    /**
     * 删除习惯
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteHabit(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = habitService.deleteHabit(id, userId);
        return Result.success(success);
    }

    /**
     * 习惯统计
     */
    @GetMapping("/stats")
    public Result<HabitStatsVO> getStats() {
        Long userId = SecurityUtils.requireCurrentUserId();
        return Result.success(habitService.getHabitStats(userId));
    }
}
