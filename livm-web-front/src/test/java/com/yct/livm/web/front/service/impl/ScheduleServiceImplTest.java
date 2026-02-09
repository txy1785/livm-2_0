package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.ScheduleDTO;
import com.yct.livm.common.model.dto.ScheduleQueryDTO;
import com.yct.livm.common.model.dto.UpDataScheduleDTO;
import com.yct.livm.common.model.pojo.Schedule;
import com.yct.livm.web.front.mapper.ScheduleMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * ScheduleServiceImpl 单元测试
 */
@ExtendWith(MockitoExtension.class)
class ScheduleServiceImplTest {

    @Mock
    private ScheduleMapper scheduleMapper;

    @InjectMocks
    private ScheduleServiceImpl scheduleService;

    private ScheduleDTO scheduleDTO;
    private Schedule schedule;
    private Long userId;

    @BeforeEach
    void setUp() {
        userId = 1L;
        
        scheduleDTO = new ScheduleDTO();
        scheduleDTO.setTitle("测试日程");
        scheduleDTO.setContent("测试内容");
        scheduleDTO.setLocation("测试地点");
        scheduleDTO.setStartTime(LocalDateTime.now().plusDays(1));
        scheduleDTO.setEndTime(LocalDateTime.now().plusDays(1).plusHours(2));
        scheduleDTO.setReminder(1);

        schedule = new Schedule();
        schedule.setId(1L);
        schedule.setUserId(userId);
        schedule.setTitle("测试日程");
        schedule.setContent("测试内容");
        schedule.setLocation("测试地点");
        schedule.setStartTime(LocalDateTime.now().plusDays(1));
        schedule.setEndTime(LocalDateTime.now().plusDays(1).plusHours(2));
        schedule.setReminder(1);
        schedule.setDelFlag(0);
    }

    @Test
    void testCreateSchedule_Success() {
        // Given
        when(scheduleMapper.insert(any(Schedule.class))).thenAnswer(invocation -> {
            Schedule s = invocation.getArgument(0);
            s.setId(1L);
            return 1;
        });

        // When
        Long scheduleId = scheduleService.createSchedule(scheduleDTO, userId);

        // Then
        assertNotNull(scheduleId);
        verify(scheduleMapper, times(1)).insert(any(Schedule.class));
    }

    @Test
    void testCreateSchedule_InvalidTime() {
        // Given
        scheduleDTO.setStartTime(LocalDateTime.now().plusDays(2));
        scheduleDTO.setEndTime(LocalDateTime.now().plusDays(1));

        // When & Then
        BusinessException exception = assertThrows(BusinessException.class, () -> {
            scheduleService.createSchedule(scheduleDTO, userId);
        });

        assertEquals(ResultCode.BAD_REQUEST, exception.getCode());
    }

    @Test
    void testCreateSchedule_DefaultReminder() {
        // Given
        scheduleDTO.setReminder(null);
        when(scheduleMapper.insert(any(Schedule.class))).thenAnswer(invocation -> {
            Schedule s = invocation.getArgument(0);
            s.setId(1L);
            return 1;
        });

        // When
        Long scheduleId = scheduleService.createSchedule(scheduleDTO, userId);

        // Then
        assertNotNull(scheduleId);
        verify(scheduleMapper, times(1)).insert(any(Schedule.class));
    }

    @Test
    void testUpdateSchedule_Success() {
        // Given
        UpDataScheduleDTO updateDTO = new UpDataScheduleDTO();
        updateDTO.setId(1L);
        updateDTO.setTitle("更新后的标题");
        LocalDateTime startDateTime = LocalDateTime.now().plusDays(2);
        updateDTO.setScheduleDate(startDateTime.toLocalDate());
        updateDTO.setStartTime(startDateTime.toLocalTime());
        LocalDateTime endDateTime = startDateTime.plusHours(2);
        updateDTO.setEndTime(endDateTime.toLocalTime());

        when(scheduleMapper.selectById(1L)).thenReturn(schedule);
        when(scheduleMapper.updateById(any(Schedule.class))).thenReturn(1);

        // When
        boolean result = scheduleService.updateSchedule(updateDTO, userId);

        // Then
        assertTrue(result);
        verify(scheduleMapper, times(1)).updateById(any(Schedule.class));
    }

    @Test
    void testUpdateSchedule_NotFound() {
        // Given
        UpDataScheduleDTO updateDTO = new UpDataScheduleDTO();
        updateDTO.setId(999L);

        when(scheduleMapper.selectById(999L)).thenReturn(null);

        // When & Then
        assertThrows(BusinessException.class, () -> {
            scheduleService.updateSchedule(updateDTO, userId);
        });
    }

    @Test
    void testPageSchedules_Success() {
        // Given
        ScheduleQueryDTO queryDTO = new ScheduleQueryDTO();
        queryDTO.setUserId(userId);
        queryDTO.setTitle("测试");

        List<Schedule> schedules = new ArrayList<>();
        schedules.add(schedule);

        Page<Schedule> page = new Page<>(1, 10);
        page.setRecords(schedules);
        page.setTotal(1);

        when(scheduleMapper.selectPage(any(Page.class), any(LambdaQueryWrapper.class)))
                .thenReturn(page);

        // When
        IPage<Schedule> result = scheduleService.pageSchedules(1, 10, queryDTO);

        // Then
        assertNotNull(result);
        assertEquals(1, result.getTotal());
        assertEquals(1, result.getRecords().size());
    }

    @Test
    void testGetSchedulesByDate_Success() {
        // Given
        List<Schedule> schedules = new ArrayList<>();
        schedules.add(schedule);

        // When
        List<Schedule> result = scheduleService.getSchedulesByDate(
                LocalDateTime.now().toLocalDate(), userId);

        // Then
        assertNotNull(result);
    }

    @Test
    void testGetScheduleById_Success() {
        // Given
        when(scheduleMapper.selectById(1L)).thenReturn(schedule);

        // When
        Schedule result = scheduleService.getScheduleById(1L, userId);

        // Then
        assertNotNull(result);
        assertEquals(1L, result.getId());
    }

    @Test
    void testGetScheduleById_NotFound() {
        // Given
        when(scheduleMapper.selectById(999L)).thenReturn(null);

        // When & Then
        assertThrows(BusinessException.class, () -> {
            scheduleService.getScheduleById(999L, userId);
        });
    }

    @Test
    void testLogicDeleteById_Success() {
        // Given
        when(scheduleMapper.selectById(1L)).thenReturn(schedule);
        when(scheduleMapper.deleteById(1L)).thenReturn(1);

        // When
        boolean result = scheduleService.logicDeleteById(1L, userId);

        // Then
        assertTrue(result);
        verify(scheduleMapper, times(1)).deleteById(1L);
    }
}
