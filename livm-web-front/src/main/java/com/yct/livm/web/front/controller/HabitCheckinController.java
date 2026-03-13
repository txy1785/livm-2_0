package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.HabitCheckinCreateDTO;
import com.yct.livm.common.model.vo.HabitCheckinDateVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IHabitCheckinService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯打卡Controller
 */
@RestController
@RequestMapping("/front/habit-checkins")
public class HabitCheckinController {

    // 健康记录，后续又需要就启用


    @Autowired
    private IHabitCheckinService checkinService;

    /**
     * 打卡
     */
    @PostMapping
    public Result<Long> createCheckin(@Valid @RequestBody HabitCheckinCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Long id = checkinService.createCheckin(dto, userId);
        return Result.success(id);
    }

    /**
     * 删除打卡
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteCheckin(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = checkinService.deleteCheckin(id, userId);
        return Result.success(success);
    }

    /**
     * 获取习惯打卡日期
     */
    @GetMapping("/dates")
    public Result<List<HabitCheckinDateVO>> listCheckinDates(
            @RequestParam Long habitId,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        List<HabitCheckinDateVO> dates = checkinService.listCheckinDates(habitId, userId, startDate, endDate);
        return Result.success(dates);
    }
}
