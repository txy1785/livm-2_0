package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yct.livm.common.constant.RedisConstant;
import com.yct.livm.common.model.pojo.Schedule;
import com.yct.livm.common.model.pojo.SysFolder;
import com.yct.livm.common.model.pojo.SysNote;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.DashboardSummaryVO;
import com.yct.livm.common.model.vo.RecentNoteVO;
import com.yct.livm.common.utils.CacheService;
import com.yct.livm.web.front.mapper.ScheduleMapper;
import com.yct.livm.web.front.mapper.SysFolderMapper;
import com.yct.livm.web.front.mapper.SysNoteMapper;
import com.yct.livm.web.front.mapper.TaskMapper;
import com.yct.livm.web.front.service.IDashboardService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/23 - 01 - 23 - 16:50
 * @Description:
 */
@Service
public class DashboardServiceImpl implements IDashboardService {

    @Autowired
    private TaskMapper taskMapper;

    @Autowired
    private ScheduleMapper scheduleMapper;

    @Autowired
    private SysNoteMapper noteMapper;

    @Autowired
    private SysFolderMapper folderMapper;

    @Autowired
    private CacheService cacheService;

    @Override
    public DashboardSummaryVO getSummary(Long userId) {
        String cacheKey = RedisConstant.DASHBOARD_SUMMARY_KEY + userId;

        DashboardSummaryVO cached = cacheService.get(cacheKey);
        if (cached != null) {
            return cached;
        }

        DashboardSummaryVO summary = new DashboardSummaryVO();

        // 1.统计代办任务数（status = 0）
        summary.setPendingTaskCount(countPendingTasks(userId));

        // 2. 统计逾期待办数（deadline <= 当前时间 且 status != 2）
        summary.setOverdueTaskCount(countOverdueTasks(userId));

        // 3. 统计今日日程数（start_time 在今天范围内）
        summary.setTodayScheduleCount(countTodaySchedules(userId));

        // 4. 统计笔记总数
        summary.setNoteCount(countNotes(userId));

        // 5.获取最近编辑的5篇笔记
        summary.setRecentNotes(getRecentNotes(userId, 5));

        cacheService.set(cacheKey, summary, RedisConstant.DASHBOARD_TTL);
        return summary;
    }

    private Long countPendingTasks(Long userId) {
        LambdaQueryWrapper<Task> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Task::getUserId, userId)
                .eq(Task::getStatus, 0)
                .eq(Task::getDelFlag, 0);

        return taskMapper.selectCount(wrapper);
    }

    private Long countOverdueTasks(Long userId) {
        // 获取当前时间
        LocalDateTime now = LocalDateTime.now();
        LambdaQueryWrapper<Task> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Task::getUserId, userId)
                .ne(Task::getStatus, 2) // 已完成的不算逾期
                .lt(Task::getDeadline, now) // deadline < 当前时间
                .isNotNull(Task::getDeadline) // deadline 不能为 null
                .eq(Task::getDelFlag, 0);

        return taskMapper.selectCount(wrapper);
    }

    private Long countTodaySchedules(Long userId) {
        // 获取今天开始时间
        LocalDateTime todayStart = LocalDate.now().atStartOfDay();
        // 获取今天结束时间
        LocalDateTime todayEnd = LocalDate.now().atTime(LocalTime.MAX);

        return scheduleMapper.selectCount(new LambdaQueryWrapper<Schedule>()
                .eq(Schedule::getUserId, userId)
                .between(Schedule::getStartTime, todayStart, todayEnd)
                .eq(Schedule::getDelFlag, 0)
        );
    }

    private Long countNotes(Long userId) {
        return noteMapper.selectCount(new LambdaQueryWrapper<SysNote>()
                .eq(SysNote::getUserId, userId)
                .eq(SysNote::getDelFlag, 0));
    }

    private List<RecentNoteVO> getRecentNotes(Long userId, Integer limit) {
        // 1. 查询最近编辑笔记，按update_time顺序排
        List<SysNote> notes = noteMapper.selectList(new LambdaQueryWrapper<SysNote>()
                .eq(SysNote::getUserId, userId)
                .eq(SysNote::getDelFlag, 0)
                .orderByAsc(SysNote::getUpdateTime)
                .last("limit " + limit)
        );

        // 2. 获取所有笔记文件夹ID集合
        List<Long> folderIds = notes.stream() // 2.1 转换为Stream流
                .map(SysNote::getFolderId)  // 2.2 提取folderId字段
                .distinct()  // 2.3 去重
                .collect(Collectors.toList()); // 2.4 收集为List<Long>

        // 3. 批量查询文件夹信息（避免 N+1 查询）
        // TODO 这两步代码看不懂
        Map<Long, String> folderMap = folderMapper.selectBatchIds(folderIds)
                .stream()
                .collect(Collectors.toMap(
                        SysFolder::getId,
                        SysFolder::getName,
                        (v1, v2) -> v1 // 如果有重复key，保留第一个
                ));

        // 4. 转换为 VO
        return notes.stream().map(note -> {
            RecentNoteVO vo = new RecentNoteVO();
            BeanUtils.copyProperties(note, vo);
            vo.setFolderName(folderMap.getOrDefault(note.getFolderId(), "未知文件夹"));
            return vo;
        }).collect(Collectors.toList());
    }
}
