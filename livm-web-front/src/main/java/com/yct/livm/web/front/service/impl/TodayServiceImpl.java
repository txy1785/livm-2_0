package com.yct.livm.web.front.service.impl;

import com.yct.livm.common.model.pojo.Schedule;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.TodayOverviewVO;
import com.yct.livm.common.model.vo.TodayScheduleVO;
import com.yct.livm.common.model.vo.TodayStatistics;
import com.yct.livm.common.model.vo.TodayTaskVO;
import com.yct.livm.web.front.mapper.ScheduleMapper;
import com.yct.livm.web.front.service.ITaskService;
import com.yct.livm.web.front.service.ITodayService;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 今日概览服务实现
 */
@Service
@RequiredArgsConstructor
public class TodayServiceImpl implements ITodayService {

    private final ITaskService taskService;
    private final ScheduleMapper scheduleMapper;

    @Override
    public TodayOverviewVO getTodayOverview(Long userId) {
        TodayOverviewVO overview = new TodayOverviewVO();

        LocalDate today = LocalDate.now();
        LocalDateTime todayStart = today.atStartOfDay();
        LocalDateTime todayEnd = today.atTime(LocalTime.MAX);

        // 1. 今日待办 / 已逾期待办：复用 TaskServiceImpl 的“今日任务视图”逻辑，保持和 /task/today 一致
        List<TodayTaskVO> todayViewTasks = taskService.getTodayTasks(userId);
        List<TodayTaskVO> todayTasks = todayViewTasks.stream()
                .filter(t -> Boolean.FALSE.equals(t.getOverdue()))
                .toList();
        List<TodayTaskVO> overdueTasks = todayViewTasks.stream()
                .filter(t -> Boolean.TRUE.equals(t.getOverdue()))
                .toList();
        overview.setTodayTasks(todayTasks);
        overview.setOverdueTasks(overdueTasks);

        // 2. 今日日程（start_time 在今天范围内）
        List<Schedule> todaySchedules = scheduleMapper.selectTodaySchedules(userId, todayStart, todayEnd);
        overview.setTodaySchedules(convertToScheduleVO(todaySchedules));

        // 3. 统计信息
        TodayStatistics statistics = calculateStatistics(todayTasks, todaySchedules, overdueTasks);
        overview.setStatistics(statistics);

        return overview;
    }

    /**
     * 转换为今日日程 VO
     */
    private List<TodayScheduleVO> convertToScheduleVO(List<Schedule> schedules) {
        LocalDateTime now = LocalDateTime.now();

        return schedules.stream().map(schedule -> {
            TodayScheduleVO vo = new TodayScheduleVO();
            BeanUtils.copyProperties(schedule, vo);

            // 是否已过期：endTime 在当前时间之前
            vo.setIsPast(schedule.getEndTime() != null && schedule.getEndTime().isBefore(now));

            // 如果有关联待办，这里只拷贝 taskId，taskName 前端可按需再查
            return vo;
        }).collect(Collectors.toList());
    }

    /**
     * 计算统计信息
     */
    private TodayStatistics calculateStatistics(
            List<TodayTaskVO> todayTasks,
            List<Schedule> todaySchedules,
            List<TodayTaskVO> overdueTasks) {

        TodayStatistics stats = new TodayStatistics();

        // 待办统计
        // totalTasks：今日视图下需要关注的待办总数 = 今日截止 + 已逾期
        int totalTasks = todayTasks.size() + overdueTasks.size();
        stats.setTotalTasks(totalTasks);

        // completedTasks：已完成的今日截止待办（逾期待办按未完成统计）
        long completedCount = todayTasks.stream()
                .filter(t -> t.getStatus() != null && t.getStatus() == 2)
                .count();
        stats.setCompletedTasks((int) completedCount);

        // 日程统计
        stats.setTotalSchedules(todaySchedules.size());
        LocalDateTime now = LocalDateTime.now();
        long pastCount = todaySchedules.stream()
                .filter(s -> s.getEndTime() != null && s.getEndTime().isBefore(now))
                .count();
        stats.setPastSchedules((int) pastCount);

        // 逾期统计
        stats.setOverdueCount(overdueTasks.size());

        // 完成率 = 今日已完成待办数 / 今日视图下待办总数（今日截止 + 已逾期）
        if (totalTasks > 0) {
            stats.setCompletionRate((double) stats.getCompletedTasks() / totalTasks * 100);
        } else {
            stats.setCompletionRate(0.0);
        }

        return stats;
    }

    // 任务类型 / 优先级名称由 TaskServiceImpl 在组装 TodayTaskVO 时已填充
}

