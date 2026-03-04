package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.ScheduleDTO;
import com.yct.livm.common.model.dto.ScheduleQueryDTO;
import com.yct.livm.common.model.dto.UpDataScheduleDTO;
import com.yct.livm.common.model.pojo.Schedule;

import java.time.LocalDate;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:04
 * @Description: 日程服务接口
 */
public interface IScheduleService extends IService<Schedule> {

    /**
     * 创建日程
     * @param scheduleDTO 日程DTO
     * @param userId 用户ID
     * @return 日程ID
     */
    Long createSchedule(ScheduleDTO scheduleDTO, Long userId);

    /**
     * 更新日程
     * @param upDataScheduleDTO 日程DTO
     * @param userId 用户ID（用于权限验证）
     * @return 是否成功
     */
    boolean updateSchedule(UpDataScheduleDTO upDataScheduleDTO, Long userId);

    /**
     * 分页查询日程
     * @param pageNum 页码
     * @param pageSize 每页大小
     * @param queryDTO 查询条件
     * @return 分页结果
     */
    IPage<Schedule> pageSchedules(Integer pageNum, Integer pageSize, ScheduleQueryDTO queryDTO);

    /**
     * 根据日期查询日程列表
     * @param scheduleDate 日程日期
     * @param userId 用户ID
     * @return 日程列表
     */
    List<Schedule> getSchedulesByDate(LocalDate scheduleDate, Long userId);

    /**
     * 根据日期范围查询日程列表（批量查询，用于优化性能）
     * @param startDate 开始日期（包含）
     * @param endDate 结束日期（包含）
     * @param userId 用户ID
     * @return 日程列表
     */
    List<Schedule> getSchedulesByDateRange(LocalDate startDate, LocalDate endDate, Long userId);

    /**
     * 根据ID查询日程（带权限验证）
     * @param scheduleId 日程ID
     * @param userId 用户ID
     * @return 日程信息
     */
    Schedule getScheduleById(Long scheduleId, Long userId);

    /**
     * 逻辑删除日程
     * @param id 日程id
     * @param userId 用户id
     * @return
     */
    boolean logicDeleteById(Long id, Long userId);

    /**
     * 从日程创建关联待办
     *
     * @param scheduleId 日程ID
     * @param taskDTO    待办信息
     * @param userId     用户ID
     * @return 新创建的待办ID
     */
    Long createTaskForSchedule(Long scheduleId, com.yct.livm.common.model.dto.TaskDTO taskDTO, Long userId);
}
