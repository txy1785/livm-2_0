package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.TaskDTO;
import com.yct.livm.common.model.dto.TaskQueryDTO;
import com.yct.livm.common.model.dto.UpDataTaskDTO;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.TodayTaskVO;

import java.time.LocalDateTime;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:04
 * @Description: 任务服务接口
 */

public interface ITaskService extends IService<Task> {

    /**
     * 创建任务
     * @param taskDTO 任务DTO
     * @param userId 用户ID
     * @return 任务ID
     */
    Long createTask(TaskDTO taskDTO, Long userId);

    /**
     * 更新任务
     * @param upDataTaskDTO 任务DTO
     * @param userId 用户ID（用于权限验证）
     * @return 是否成功
     */
    boolean updateTask(UpDataTaskDTO upDataTaskDTO, Long userId);

    /**
     * 更新任务状态
     * @param taskId 任务ID
     * @param status 新状态
     * @param userId 用户ID（用于权限验证）
     * @return 是否成功
     */
    boolean updateTaskStatus(Long taskId, Integer status, Long userId);

    /**
     * 分页查询任务
     * @param pageNum 页码
     * @param pageSize 每页大小
     * @param queryDTO 查询条件
     * @return 分页结果
     */
    IPage<Task> pageTasks(Integer pageNum, Integer pageSize, TaskQueryDTO queryDTO, Long userId);

    /**
     * 根据ID查询任务（带权限验证）
     * @param taskId 任务ID
     * @param userId 用户ID
     * @return 任务信息
     */
    Task getTaskById(Long taskId, Long userId);

    /**
     * 逻辑删除任务
     * @param id 任务id
     * @param userId 用户id
     * @return
     */
    boolean logicDeleteById(Long id, Long userId);

    /**
     * 获取今日任务列表（聚合：今日截止 + 已逾期 + 进行中）
     *
     * @param userId 用户ID
     * @return 今日任务列表
     */
    List<TodayTaskVO> getTodayTasks(Long userId);

    /**
     * 任务延期
     * @param id
     * @param extendTime
     * @param userId
     */
    boolean updateTaskEndTime(Long id, LocalDateTime extendTime, Long userId);

    /**
     * 设为今日待办
     * @param id 任务ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean setTaskAsToday(Long id, Long userId);

    /**
     * 获取用户的所有任务（不分页，用于导出）
     * @param userId 用户ID
     * @return 任务列表
     */
    List<Task> listByUserId(Long userId);

    /**
     * 为待办创建关联日程
     *
     * @param taskId      待办ID
     * @param scheduleDTO 日程信息
     * @param userId      用户ID
     * @return 新创建的日程ID
     */
    Long createScheduleForTask(Long taskId, com.yct.livm.common.model.dto.ScheduleDTO scheduleDTO, Long userId);

    /**
     * 取消待办与日程的关联
     *
     * @param taskId     待办ID
     * @param scheduleId 日程ID
     * @param userId     用户ID
     * @return 是否成功
     */
    boolean removeScheduleLink(Long taskId, Long scheduleId, Long userId);
}
