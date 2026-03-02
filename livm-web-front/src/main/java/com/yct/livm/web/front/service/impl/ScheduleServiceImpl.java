package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.constant.ExceptionMessage;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.ScheduleDTO;
import com.yct.livm.common.model.dto.ScheduleQueryDTO;
import com.yct.livm.common.model.dto.UpDataScheduleDTO;
import com.yct.livm.common.model.pojo.Schedule;
import com.yct.livm.web.front.mapper.ScheduleMapper;
import com.yct.livm.web.front.service.IScheduleService;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:04
 * @Description:
 */
@Service
public class ScheduleServiceImpl extends ServiceImpl<ScheduleMapper, Schedule> implements IScheduleService {

    @Override
    public Long createSchedule(ScheduleDTO scheduleDTO, Long userId) {

        // 1. 验证时间逻辑（开始时间不能超过结束时间）
        if (scheduleDTO.getStartTime() != null && scheduleDTO.getEndTime() != null) {
            if (scheduleDTO.getStartTime().isAfter(scheduleDTO.getEndTime())) {
                throw new BusinessException(ResultCode.BAD_REQUEST, ExceptionMessage.START_TIME_NOT_IS_AFTER_END_TIME);
            }
        }

        // 2. 创建日程对象（创建 pojo 对象）
        Schedule schedule = new Schedule();
        // 2.1 复制属性
        BeanUtils.copyProperties(scheduleDTO, schedule);

        // 3. 设置用户ID
        schedule.setUserId(userId);

        // 4. 设置默认值
        if (scheduleDTO.getReminder() == null) {
            // 4.1 默认不提醒
            schedule.setReminder(0);
        }

        // 5. 保存日程
        this.save(schedule);

        // 6. 返回保存对象ID
        return schedule.getId();
    }

    @Override
    public boolean updateSchedule(UpDataScheduleDTO upDataScheduleDTO, Long userId) {

        // 1.检查日程是否属于当前用户
        this.getScheduleById(upDataScheduleDTO.getId(), userId);

        // 2.验证时间逻辑
        if (upDataScheduleDTO.getStartTime() != null && upDataScheduleDTO.getEndTime() != null) {
            if (upDataScheduleDTO.getStartTime().isAfter(upDataScheduleDTO.getEndTime())) {
                throw new BusinessException(ResultCode.BAD_REQUEST, ExceptionMessage.START_TIME_NOT_IS_AFTER_END_TIME);
            }
        }

        // 3.复制属性
        // 3.1 创建对象
        Schedule schedule = new Schedule();
        BeanUtils.copyProperties(upDataScheduleDTO, schedule);

        // 4.确保用户ID不被修改
        schedule.setUserId(userId);

        // 5.更新日程
        boolean success = this.updateById(schedule);

        // 6.返回结果
        return success;
    }

    @Override
    public IPage<Schedule> pageSchedules(Integer pageNum, Integer pageSize, ScheduleQueryDTO queryDTO) {

        // 1. 创建分页对象
        Page<Schedule> page = new Page<>(pageNum, pageSize);

        // 2. 构建查询条件
        LambdaQueryWrapper<Schedule> queryWrapper = this.buildQueryWrapper(queryDTO);

        // 2.1 按日程日期和开始时间排序
        queryWrapper.orderByAsc(Schedule::getStartTime);

        // 3. 返回查询结果
        return this.page(page, queryWrapper);
    }

    @Override
    public List<Schedule> getSchedulesByDate(LocalDate scheduleDate, Long userId) {
        // 计算当天的开始和结束时间
        LocalDateTime startOfDay = scheduleDate.atStartOfDay();
        LocalDateTime endOfDay = scheduleDate.atTime(23, 59, 59);
        
        return lambdaQuery()
                .eq(Schedule::getUserId, userId)
                .eq(Schedule::getDelFlag, 0)
                .ge(Schedule::getStartTime, startOfDay)
                .le(Schedule::getStartTime, endOfDay)
                .orderByAsc(Schedule::getStartTime)
                .list();
    }

    @Override
    public List<Schedule> getSchedulesByDateRange(LocalDate startDate, LocalDate endDate, Long userId) {
        // 计算开始日期的开始时间和结束日期的结束时间
        LocalDateTime startOfStartDay = startDate.atStartOfDay();
        LocalDateTime endOfEndDay = endDate.atTime(23, 59, 59);
        
        return lambdaQuery()
                .eq(Schedule::getUserId, userId)
                .eq(Schedule::getDelFlag, 0)
                .ge(Schedule::getStartTime, startOfStartDay)
                .le(Schedule::getStartTime, endOfEndDay)
                .orderByAsc(Schedule::getStartTime)
                .list();
    }

    @Override
    public Schedule getScheduleById(Long scheduleId, Long userId) {
        Schedule exitsSchedule = this.getById(scheduleId);
        if (exitsSchedule == null || exitsSchedule.getDelFlag() == 1) {
            throw new BusinessException(ResultCode.SCHEDULE_NOT_FOUND);
        }
        if (!exitsSchedule.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FORBIDDEN, ExceptionMessage.FORBIDDEN_GET_SCHEDULE);
        }


        return exitsSchedule;
    }

    @Override
    public boolean logicDeleteById(Long id, Long userId) {
        // 1.验证权限
        this.getScheduleById(id, userId);
        // 2. 逻辑删除
        boolean success = this.removeById(id);
        return success;
    }

    /**
     * 构建查询条件
     */
    private LambdaQueryWrapper<Schedule> buildQueryWrapper(ScheduleQueryDTO queryDTO) {
        LambdaQueryWrapper<Schedule> queryWrapper = new LambdaQueryWrapper<>();

        // 标题（模糊匹配）
        if (queryDTO.getTitle() != null) {
            queryWrapper.like(Schedule::getTitle, queryDTO.getTitle());
        }

        // 用户ID（只能查询当前登录用户的日程）
        if (queryDTO.getUserId() != null) {
            queryWrapper.eq(Schedule::getUserId, queryDTO.getUserId());
        }

        // 日程日期范围
        if (queryDTO.getScheduleDateBegin() != null) {
            queryWrapper.ge(Schedule::getStartTime, queryDTO.getScheduleDateBegin());
        }
        if (queryDTO.getScheduleDateEnd() != null) {
            queryWrapper.le(Schedule::getEndTime, queryDTO.getScheduleDateEnd());
        }

        // 是否提醒
        if (queryDTO.getReminder() != null) {
            queryWrapper.eq(Schedule::getReminder, queryDTO.getReminder());
        }

        // 查询非删除
        queryWrapper.eq(Schedule::getDelFlag, 0);

        return queryWrapper;

    }
}
