package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.HabitCheckinCreateDTO;
import com.yct.livm.common.model.dto.HabitCheckinNoteDTO;
import com.yct.livm.common.model.pojo.Habit;
import com.yct.livm.common.model.pojo.HabitCheckin;
import com.yct.livm.common.model.pojo.HabitCheckinNote;
import com.yct.livm.common.model.vo.HabitCheckinDateVO;
import com.yct.livm.web.front.mapper.HabitCheckinMapper;
import com.yct.livm.web.front.mapper.HabitCheckinNoteMapper;
import com.yct.livm.web.front.mapper.HabitMapper;
import com.yct.livm.web.front.service.IHabitCheckinService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;


/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯打卡服务实现
 */
@Service
public class HabitCheckinServiceImpl extends ServiceImpl<HabitCheckinMapper, HabitCheckin>
        implements IHabitCheckinService {

    private final HabitMapper habitMapper;
    private final HabitCheckinNoteMapper noteMapper;

    public HabitCheckinServiceImpl(HabitMapper habitMapper, HabitCheckinNoteMapper noteMapper) {
        this.habitMapper = habitMapper;
        this.noteMapper = noteMapper;
    }

    @Override
    @Transactional
    public Long createCheckin(HabitCheckinCreateDTO dto, Long userId) {
        Habit habit = habitMapper.selectById(dto.getHabitId());
        if (habit == null || habit.getDelFlag() != null && habit.getDelFlag() != 0) {
            throw new BusinessException(ResultCode.NOT_FOUND);
        }
        if (!habit.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }

        HabitCheckin checkin = findTodayCheckin(dto.getHabitId(), userId, dto.getCheckinDate());
        if (checkin == null) {
            checkin = new HabitCheckin();
            checkin.setHabitId(dto.getHabitId());
            checkin.setUserId(userId);
            checkin.setCheckinDate(dto.getCheckinDate());
            checkin.setDuration(dto.getDuration());
            this.save(checkin);
        } else {
            Integer current = checkin.getDuration() == null ? 0 : checkin.getDuration();
            Integer add = dto.getDuration() == null ? 0 : dto.getDuration();
            checkin.setDuration(current + add);
            this.updateById(checkin);
        }

        if (dto.getNotes() != null && !dto.getNotes().isEmpty()) {
            HabitCheckinNoteDTO noteDTO = dto.getNotes().get(0);
            HabitCheckinNote note = new HabitCheckinNote();
            note.setCheckinId(checkin.getId());
            note.setNoteType(noteDTO.getNoteType());
            note.setContent(noteDTO.getContent());
            note.setImageUrl(noteDTO.getImageUrl());
            noteMapper.insert(note);
        }

        incrementTotalCount(dto.getHabitId());
        return checkin.getId();
    }

    @Override
    public boolean deleteCheckin(Long id, Long userId) {
        HabitCheckin checkin = this.getById(id);
        if (checkin == null || checkin.getDelFlag() != null && checkin.getDelFlag() != 0) {
            throw new BusinessException(ResultCode.NOT_FOUND);
        }
        if (!checkin.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        return this.removeById(id);
    }

    private HabitCheckin findTodayCheckin(Long habitId, Long userId, LocalDate date) {
        LambdaQueryWrapper<HabitCheckin> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HabitCheckin::getHabitId, habitId)
                .eq(HabitCheckin::getUserId, userId)
                .eq(HabitCheckin::getDelFlag, 0)
                .eq(HabitCheckin::getCheckinDate, date)
                .last("limit 1");
        return this.getOne(wrapper, false);
    }

    @Override
    public List<HabitCheckinDateVO> listCheckinDates(Long habitId, Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HabitCheckin> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HabitCheckin::getHabitId, habitId)
                .eq(HabitCheckin::getUserId, userId)
                .eq(HabitCheckin::getDelFlag, 0);
        if (startDate != null) {
            wrapper.ge(HabitCheckin::getCheckinDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HabitCheckin::getCheckinDate, endDate);
        }
        wrapper.orderByAsc(HabitCheckin::getCheckinDate)
                .orderByAsc(HabitCheckin::getId);
        return this.list(wrapper).stream()
                .map(record -> {
                    HabitCheckinDateVO vo = new HabitCheckinDateVO();
                    vo.setId(record.getId());
                    vo.setDate(record.getCheckinDate().toString());
                    return vo;
                })
                .toList();
    }

    private void incrementTotalCount(Long habitId) {
        Habit habit = habitMapper.selectById(habitId);
        if (habit == null) {
            return;
        }
        Integer total = habit.getTotalCount() == null ? 0 : habit.getTotalCount();
        habit.setTotalCount(total + 1);
        habitMapper.updateById(habit);
    }
}
