package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.HabitCreateDTO;
import com.yct.livm.common.model.dto.HabitUpdateDTO;
import com.yct.livm.common.model.pojo.Habit;
import com.yct.livm.common.model.pojo.HabitCheckin;
import com.yct.livm.common.model.pojo.HabitTemplate;
import com.yct.livm.common.model.vo.HabitCheckinCardVO;
import com.yct.livm.common.model.vo.HabitCheckinOverviewVO;
import com.yct.livm.common.model.vo.HabitStatsVO;
import com.yct.livm.common.model.vo.HabitWeekDayVO;
import com.yct.livm.web.front.mapper.HabitCheckinMapper;
import com.yct.livm.web.front.mapper.HabitMapper;
import com.yct.livm.web.front.mapper.HabitTemplateMapper;
import com.yct.livm.web.front.service.IHabitService;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.*;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯服务实现
 */
@Service
public class HabitServiceImpl extends ServiceImpl<HabitMapper, Habit> implements IHabitService {

    private final HabitTemplateMapper templateMapper;
    private final HabitCheckinMapper checkinMapper;

    public HabitServiceImpl(HabitTemplateMapper templateMapper, HabitCheckinMapper checkinMapper) {
        this.templateMapper = templateMapper;
        this.checkinMapper = checkinMapper;
    }

    @Override
    public HabitCheckinOverviewVO getHabitOverview(Long userId) {
        HabitCheckinOverviewVO overview = new HabitCheckinOverviewVO();
        List<HabitWeekDayVO> weekDays = buildWeekDays();

        LocalDate startDate = LocalDate.parse(weekDays.get(0).getDate());
        LocalDate endDate = LocalDate.parse(weekDays.get(weekDays.size() - 1).getDate());

        LambdaQueryWrapper<Habit> habitWrapper = new LambdaQueryWrapper<>();
        habitWrapper.eq(Habit::getUserId, userId)
                .eq(Habit::getDelFlag, 0)
                .eq(Habit::getIsEnabled, 1)
                .orderByAsc(Habit::getCreateTime);
        List<Habit> habits = this.list(habitWrapper);

        List<Long> habitIds = habits.stream().map(Habit::getId).toList();
        Map<Long, List<String>> habitCheckins = habitIds.isEmpty()
                ? new HashMap<>()
                : listCheckinsByHabit(habitIds, startDate, endDate, userId);

        Map<Long, Integer> totalMinutesMap = habitIds.isEmpty()
                ? new HashMap<>()
                : calcTotalMinutes(habitIds, userId);

        List<HabitCheckinCardVO> cards = habits.stream().map(habit -> {
            HabitCheckinCardVO card = new HabitCheckinCardVO();
            card.setId(habit.getId());
            card.setTitle(resolveHabitTitle(habit));
            card.setDescription(buildDescription(habit));
            card.setHabitType(habit.getHabitType());
            card.setTargetValue(habit.getTargetValue());
            card.setUnit(habit.getUnit());
            card.setTotalCount(habit.getTotalCount());
            card.setTotalMinutes(totalMinutesMap.getOrDefault(habit.getId(), 0));
            card.setCheckedDates(habitCheckins.getOrDefault(habit.getId(), Collections.emptyList()));
            return card;
        }).collect(Collectors.toList());

        overview.setWeekDays(weekDays);
        overview.setHabits(cards);
        return overview;
    }

    @Override
    public Long createHabit(HabitCreateDTO dto, Long userId) {
        Habit habit = new Habit();
        BeanUtils.copyProperties(dto, habit);
        habit.setUserId(userId);
        if (habit.getIsEnabled() == null) {
            habit.setIsEnabled(1);
        }
        this.save(habit);
        return habit.getId();
    }

    @Override
    public boolean updateHabit(HabitUpdateDTO dto, Long userId) {
        Habit habit = this.getById(dto.getId());
        if (habit == null || habit.getDelFlag() != null && habit.getDelFlag() != 0) {
            throw new BusinessException(ResultCode.NOT_FOUND);
        }
        if (!habit.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }

        BeanUtils.copyProperties(dto, habit);
        habit.setUserId(userId);
        return this.updateById(habit);
    }

    @Override
    public boolean deleteHabit(Long id, Long userId) {
        Habit habit = this.getById(id);
        if (habit == null || habit.getDelFlag() != null && habit.getDelFlag() != 0) {
            throw new BusinessException(ResultCode.NOT_FOUND);
        }
        if (!habit.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        return this.removeById(id);
    }

    @Override
    public HabitStatsVO getHabitStats(Long userId) {
        List<HabitWeekDayVO> weekDays = buildWeekDays();
        List<String> labels = weekDays.stream().map(HabitWeekDayVO::getLabel).toList();
        List<String> dates = weekDays.stream().map(HabitWeekDayVO::getDate).toList();

        LambdaQueryWrapper<HabitCheckin> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HabitCheckin::getUserId, userId)
                .eq(HabitCheckin::getDelFlag, 0)
                .ge(HabitCheckin::getCheckinDate, LocalDate.parse(dates.get(0)))
                .le(HabitCheckin::getCheckinDate, LocalDate.parse(dates.get(dates.size() - 1)));

        List<HabitCheckin> records = checkinMapper.selectList(wrapper);

        List<Long> timeHabitIds = this.lambdaQuery()
                .eq(Habit::getUserId, userId)
                .eq(Habit::getDelFlag, 0)
                .eq(Habit::getHabitType, 1)
                .list()
                .stream()
                .map(Habit::getId)
                .toList();

        Map<String, Integer> minutesMap = records.stream()
                .filter(record -> timeHabitIds.contains(record.getHabitId()))
                .collect(Collectors.groupingBy(
                        record -> record.getCheckinDate().toString(),
                        Collectors.summingInt(record -> record.getDuration() == null ? 0 : record.getDuration())
                ));

        List<Long> countHabitIds = this.lambdaQuery()
                .eq(Habit::getUserId, userId)
                .eq(Habit::getDelFlag, 0)
                .eq(Habit::getHabitType, 2)
                .list()
                .stream()
                .map(Habit::getId)
                .toList();

        Map<String, Long> countMap = records.stream()
                .filter(record -> countHabitIds.contains(record.getHabitId()))
                .collect(Collectors.groupingBy(
                        record -> record.getCheckinDate().toString(),
                        Collectors.counting()
                ));

        List<Integer> focusMinutes = dates.stream()
                .map(date -> minutesMap.getOrDefault(date, 0))
                .toList();

        List<Integer> checkinCounts = dates.stream()
                .map(date -> countMap.getOrDefault(date, 0L).intValue())
                .toList();

        HabitStatsVO stats = new HabitStatsVO();
        stats.setLabels(labels);
        stats.setDates(dates);
        stats.setFocusMinutes(focusMinutes);
        stats.setCheckinCounts(checkinCounts);
        return stats;
    }

    private List<HabitWeekDayVO> buildWeekDays() {
        List<HabitWeekDayVO> days = new ArrayList<>();
        LocalDate now = LocalDate.now();
        for (int i = 6; i >= 0; i--) {
            LocalDate date = now.minusDays(i);
            HabitWeekDayVO dayVO = new HabitWeekDayVO();
            dayVO.setDate(date.toString());
            dayVO.setLabel(resolveWeekLabel(date.getDayOfWeek().getValue()));
            dayVO.setDay(date.getDayOfMonth());
            days.add(dayVO);
        }
        return days;
    }

    private String resolveWeekLabel(int dayOfWeek) {
        return switch (dayOfWeek) {
            case 1 -> "一";
            case 2 -> "二";
            case 3 -> "三";
            case 4 -> "四";
            case 5 -> "五";
            case 6 -> "六";
            default -> "日";
        };
    }

    private Map<Long, List<String>> listCheckinsByHabit(
            List<Long> habitIds,
            LocalDate startDate,
            LocalDate endDate,
            Long userId
    ) {
        LambdaQueryWrapper<HabitCheckin> wrapper = new LambdaQueryWrapper<>();
        wrapper.in(HabitCheckin::getHabitId, habitIds)
                .eq(HabitCheckin::getUserId, userId)
                .eq(HabitCheckin::getDelFlag, 0)
                .ge(HabitCheckin::getCheckinDate, startDate)
                .le(HabitCheckin::getCheckinDate, endDate);

        List<HabitCheckin> records = checkinMapper.selectList(wrapper);
        return records.stream().collect(Collectors.groupingBy(
                HabitCheckin::getHabitId,
                Collectors.mapping(r -> r.getCheckinDate().toString(), Collectors.toList())
        ));
    }

    private Map<Long, Integer> calcTotalMinutes(List<Long> habitIds, Long userId) {
        if (habitIds == null || habitIds.isEmpty()) {
            return new HashMap<>();
        }
        LambdaQueryWrapper<HabitCheckin> wrapper = new LambdaQueryWrapper<>();
        wrapper.in(HabitCheckin::getHabitId, habitIds)
                .eq(HabitCheckin::getUserId, userId)
                .eq(HabitCheckin::getDelFlag, 0);
        List<HabitCheckin> records = checkinMapper.selectList(wrapper);
        return records.stream().collect(Collectors.groupingBy(
                HabitCheckin::getHabitId,
                Collectors.summingInt(record -> record.getDuration() == null ? 0 : record.getDuration())
        ));
    }

    private String resolveHabitTitle(Habit habit) {
        if (habit.getTemplateId() == null) {
            return habit.getName();
        }
        HabitTemplate template = templateMapper.selectById(habit.getTemplateId());
        if (template == null) {
            return habit.getName();
        }
        return template.getName();
    }

    // 添加打卡
    private String buildDescription(Habit habit) {
        if (habit.getHabitType() != null && habit.getHabitType() == 1) {
            if (habit.getTargetValue() != null && habit.getUnit() != null) {
                // 拼接描述
                return habit.getTargetValue() + habit.getUnit(); 
            }
            return "时长打卡";
        }
        return "次数打卡";
    }
}
