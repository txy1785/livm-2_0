package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.constant.EventTypeConstant;
import com.yct.livm.common.constant.RedisConstant;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.TaskDTO;
import com.yct.livm.common.model.dto.TaskQueryDTO;
import com.yct.livm.common.model.dto.UpDataTaskDTO;
import com.yct.livm.common.model.pojo.Schedule;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.TodayTaskVO;
import com.yct.livm.common.utils.CacheService;
import com.yct.livm.web.front.mapper.ScheduleMapper;
import com.yct.livm.web.front.mapper.TaskMapper;
import com.yct.livm.web.front.service.ITaskService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:00
 * @Description: 任务服务实现类
 */
@Service
public class TaskServiceImpl extends ServiceImpl<TaskMapper, Task> implements ITaskService {

    @Autowired
    private CacheService cacheService;

    @Autowired
    private ScheduleMapper scheduleMapper;

    @Autowired
    private TaskMapper taskMapper;

    @Override
    public Long createTask(TaskDTO taskDTO, Long userId) {
        // 1. 创建任务对象
        Task task = new Task();
        BeanUtils.copyProperties(taskDTO, task);

        // 2. 设置用户ID
        task.setUserId(userId);

        // 3. 设置默认值
        if (task.getTaskType() == null) {
            task.setTaskType(1); // 默认日常
        }
        if (task.getPriority() == null) {
            task.setPriority(2); // 默认中
        }
        if (task.getStatus() == null) {
            task.setStatus(0); // 默认待办
        }

        // 4. 保存任务
        save(task);

        // 5. 清除相关缓存
        clearTaskCaches(userId);

        return task.getId();
    }

    @Override
    public boolean updateTask(UpDataTaskDTO upDataTaskDTO, Long userId) {
        // 1. 检查任务是否存在且属于当前用户
        this.getTaskById(upDataTaskDTO.getId(), userId);

        // 2. 复制属性
        Task task = new Task();
        BeanUtils.copyProperties(upDataTaskDTO, task);

        // 3. 确保用户ID不被修改
        task.setUserId(userId);

        // 4. 更新任务
        boolean result = updateById(task);

        if (result) {
            clearTaskCaches(userId);
            clearTaskDetailCache(upDataTaskDTO.getId());
        }

        return result;
    }

    @Override
    public boolean updateTaskStatus(Long taskId, Integer status, Long userId) {
        // 1. 检查任务是否存在且属于当前用户
        Task task = getTaskById(taskId, userId);

        // 2. 验证状态值
        if (status < 0 || status > 2) {
            throw new BusinessException(ResultCode.TASK_STATUS_ERROR, "任务状态值无效");
        }

        // 3. 更新状态
        task.setStatus(status);
        boolean result = updateById(task);

        if (result) {
            clearTaskCaches(userId);
            clearTaskDetailCache(taskId);
        }

        return result;
    }

    @Override
    public IPage<Task> pageTasks(Integer pageNum, Integer pageSize, TaskQueryDTO queryDTO, Long userId) {
        Page<Task> page = new Page<>(pageNum, pageSize);
        queryDTO.setUserId(userId);
        LambdaQueryWrapper<Task> wrapper = buildQueryWrapper(queryDTO);
        // 按创建时间倒序
        wrapper.orderByDesc(Task::getCreateTime);

        return page(page, wrapper);
    }

    @Override
    public Task getTaskById(Long taskId, Long userId) {
        Task task = getById(taskId);
        if (task == null || task.getDelFlag() == 1) {
            throw new BusinessException(ResultCode.TASK_NOT_FOUND);
        }

        // 权限验证：只能查看自己的任务（管理员可以查看所有任务，这里简化处理）
        if (!task.getUserId().equals(userId)) { // 当任务id等于登录ID时，说明是自己的任务
            throw new BusinessException(ResultCode.FORBIDDEN, "无权访问该任务");
        }

        return task;
    }

    @Override
    public boolean logicDeleteById(Long id, Long userId) {
        // 1. 验证权限
        // 这里直接复用代码
        this.getTaskById(id, userId);

        // 2. 删除
        boolean result = this.removeById(id);

        if (result) {
            clearTaskCaches(userId);
            clearTaskDetailCache(id);
        }

        return result;
    }

    @Override
    public List<TodayTaskVO> getTodayTasks(Long userId) {
        // 1. 获取今日开始/结束时间
        LocalDateTime todayStart = LocalDate.now().atStartOfDay();
        LocalDateTime todayEnd = LocalDate.now().atTime(LocalTime.MAX);
        // 2. 当前时间（用于判断是否逾期）
        LocalDateTime now = LocalDateTime.now();

        // 3. 构建查询条件：今日截止 + 已逾期 + 进行中
        //    注意：这里使用新的 deadline 字段，而不再使用已废弃的 endTime
        LambdaQueryWrapper<Task> wrapper = new LambdaQueryWrapper<>();
        wrapper
                .eq(Task::getUserId, userId)
                .eq(Task::getDelFlag, 0)
                .and(w -> w
                        // 条件1：今日截止（deadline 在今天范围内）
                        .between(Task::getDeadline, todayStart, todayEnd)
                        // 条件2：已逾期（deadline < 当前时间 且 status != 2（已完成））
                        .or(w2 -> w2.lt(Task::getDeadline, now).ne(Task::getStatus, 2))
                        // 条件3：进行中
                        .or(w3 -> w3.eq(Task::getStatus, 1))
                )
                .orderByAsc(Task::getPriority)
                .orderByAsc(Task::getDeadline);

        List<Task> tasks = this.list(wrapper);

        // 4. 转换为 VO，并计算是否逾期/是否有关联日程
        return tasks.stream().map(task -> {
            TodayTaskVO vo = new TodayTaskVO();
            BeanUtils.copyProperties(task, vo);

            // 计算是否逾期：deadline < 当前时间 且 status != 2（已完成）
            vo.setOverdue(task.getDeadline() != null
                    && task.getDeadline().isBefore(now)
                    && task.getStatus() != null
                    && task.getStatus() != 2);

            // 是否有关联日程
            boolean hasSchedule = task.getScheduleId() != null
                    || (task.getScheduleIds() != null && !task.getScheduleIds().isEmpty());
            vo.setHasSchedule(hasSchedule);

            // 设置任务类型名称 / 优先级名称
            vo.setTaskTypeName(getTaskTypeName(task.getTaskType()));
            vo.setPriorityName(getPriorityName(task.getPriority()));

            return vo;
        }).collect(Collectors.toList());
    }

    @Override
    public List<Task> listByUserId(Long userId) {
        LambdaQueryWrapper<Task> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Task::getUserId, userId)
                .eq(Task::getDelFlag, 0)
                .orderByDesc(Task::getCreateTime);
        return this.list(wrapper);
    }

    @Override
    public Long createScheduleForTask(Long taskId, com.yct.livm.common.model.dto.ScheduleDTO scheduleDTO, Long userId) {
        // 1. 验证待办存在且属于当前用户
        Task task = taskMapper.selectById(taskId);
        if (task == null || task.getDelFlag() != 0 || !task.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.TASK_NOT_FOUND);
        }

        // 2. 创建日程
        Schedule schedule = new Schedule();
        BeanUtils.copyProperties(scheduleDTO, schedule);
        schedule.setUserId(userId);
        schedule.setTaskId(taskId);
        schedule.setEventType(EventTypeConstant.TASK_EXECUTION);

        scheduleMapper.insert(schedule);

        // 3. 更新待办的关联日程ID / 列表
        if (task.getScheduleId() == null) {
            task.setScheduleId(schedule.getId());
        } else {
            String scheduleIds = task.getScheduleIds();
            if (scheduleIds == null || scheduleIds.isEmpty()) {
                scheduleIds = "[" + task.getScheduleId() + "," + schedule.getId() + "]";
            } else {
                // 简单字符串追加，假定格式为 JSON 数组字符串
                scheduleIds = scheduleIds.substring(0, scheduleIds.length() - 1) + "," + schedule.getId() + "]";
            }
            task.setScheduleIds(scheduleIds);
        }

        taskMapper.updateById(task);

        // 4. 清缓存
        clearTaskCaches(userId);
        clearTaskDetailCache(taskId);

        return schedule.getId();
    }

    @Override
    public boolean removeScheduleLink(Long taskId, Long scheduleId, Long userId) {
        // 1. 验证待办存在且属于当前用户
        Task task = taskMapper.selectById(taskId);
        if (task == null || task.getDelFlag() != 0 || !task.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.TASK_NOT_FOUND);
        }

        // 2. 删除日程（如果确认为该待办的关联日程）
        Schedule schedule = scheduleMapper.selectById(scheduleId);
        if (schedule != null && schedule.getTaskId() != null && schedule.getTaskId().equals(taskId)) {
            scheduleMapper.deleteById(scheduleId);
        }

        // 3. 更新待办的关联信息（简单处理：如果主 scheduleId 等于传入的 scheduleId，则置空；
        //    scheduleIds 不做复杂拆分，后续如有需要可扩展为真正的 JSON 维护）
        if (task.getScheduleId() != null && task.getScheduleId().equals(scheduleId)) {
            task.setScheduleId(null);
        }

        taskMapper.updateById(task);

        // 4. 清缓存
        clearTaskCaches(userId);
        clearTaskDetailCache(taskId);

        return true;
    }

    @Override
    public boolean updateTaskEndTime(Long id, LocalDateTime extendTime, Long userId) {
        Task oldTask = this.getTaskById(id, userId);
        Task task = new Task();
        task.setUserId(userId); // 确保用户id不能修改
        task.setId(id);

        // 使用新的 deadline 字段进行延期
        LocalDateTime currentDeadline = oldTask.getDeadline();

        if (extendTime == null) {
            // 默认在当前截止时间基础上顺延一天
            if (currentDeadline == null) {
                // 如原来没有截止时间，则从当前时间顺延一天
                task.setDeadline(LocalDateTime.now().plusDays(1));
            } else {
                task.setDeadline(currentDeadline.plusDays(1));
            }
        } else {
            if (currentDeadline != null && extendTime.isBefore(currentDeadline)) {
                throw new BusinessException(ResultCode.BAD_REQUEST, "延期时间不能在原截止时间之前");
            }
            task.setDeadline(extendTime);
        }

        boolean result = this.updateById(task);

        if (result) {
            clearTaskCaches(userId);
            clearTaskDetailCache(id);
        }

        return result;
    }

    @Override
    public boolean setTaskAsToday(Long id, Long userId) {
        Task task = this.getTaskById(id, userId);
        Task update = new Task();
        update.setId(task.getId());
        update.setUserId(userId);

        LocalDateTime todayEnd = LocalDate.now().atTime(LocalTime.MAX);
        LocalDateTime currentDeadline = task.getDeadline();

        if (currentDeadline == null || currentDeadline.isAfter(todayEnd)) {
            update.setDeadline(todayEnd);
        }

        update.setStatus(0);

        boolean result = this.updateById(update);
        if (result) {
            clearTaskCaches(userId);
            clearTaskDetailCache(id);
        }
        return result;
    }

    /**
     * 构建查询条件
     */
    private LambdaQueryWrapper<Task> buildQueryWrapper(TaskQueryDTO queryDTO) {
        LambdaQueryWrapper<Task> wrapper = new LambdaQueryWrapper<>();

        // 任务名称模糊查询
        if (StringUtils.hasText(queryDTO.getTaskName())) {
            wrapper.like(Task::getTaskName, queryDTO.getTaskName());
        }

        // 任务类型
        if (queryDTO.getTaskType() != null) {
            wrapper.eq(Task::getTaskType, queryDTO.getTaskType());
        }

        // 优先级
        if (queryDTO.getPriority() != null) {
            wrapper.eq(Task::getPriority, queryDTO.getPriority());
        }

        // 状态
        if (queryDTO.getStatus() != null) {
            wrapper.eq(Task::getStatus, queryDTO.getStatus());
        }

        // 用户ID（重要：只查询当前用户的任务）
        if (queryDTO.getUserId() != null) {
            wrapper.eq(Task::getUserId, queryDTO.getUserId());
        }

        // 开始时间范围
        if (queryDTO.getStartTimeBegin() != null) {
            // 旧字段 startTime 已废弃，这里暂不基于开始时间筛选，避免使用不存在的列
        }
        if (queryDTO.getStartTimeEnd() != null) {
            // 同上，startTime 已废弃，这里保留参数但不参与查询
        }

        // 结束时间范围
        if (queryDTO.getEndTimeBegin() != null) {
            // 旧字段 endTime 已废弃，改为使用 deadline 作为筛选条件
            wrapper.ge(Task::getDeadline, queryDTO.getEndTimeBegin());
        }
        if (queryDTO.getEndTimeEnd() != null) {
            // 旧字段 endTime 已废弃，改为使用 deadline 作为筛选条件
            wrapper.le(Task::getDeadline, queryDTO.getEndTimeEnd());
        }

        // 只查询未删除的记录
        wrapper.eq(Task::getDelFlag, 0);

        return wrapper;
    }

    /**
     * 清除用户任务相关缓存
     */
    private void clearTaskCaches(Long userId) {
        // 清除任务列表缓存
        cacheService.deleteByPattern(RedisConstant.TASK_LIST_KEY + userId + ":*");
        // 清除今日任务缓存
        cacheService.delete(RedisConstant.TASK_TODAY_KEY + userId);
        // 清除仪表盘缓存
        cacheService.delete(RedisConstant.DASHBOARD_SUMMARY_KEY + userId);
    }

    /**
     * 清除任务详情缓存
     */
    private void clearTaskDetailCache(Long taskId) {
        cacheService.delete(RedisConstant.TASK_DETAIL_KEY + taskId);
    }

    /**
     * 获取任务类型名称
     */
    private String getTaskTypeName(Integer taskType) {
        if (taskType == null) {
            return "未知任务名称";
        }
        switch (taskType) {
            case 1:
                return "日常";
            case 2:
                return "工作";
            case 3:
                return "学习";
            default:
                return "未知";
        }
    }


    /**
     * 获取优先级名称
     */
    private String getPriorityName(Integer priority) {
        if (priority == null) {
            return "未知";
        }
        switch (priority) {
            case 1:
                return "高";
            case 2:
                return "中";
            case 3:
                return "低";
            default:
                return "未知";
        }
    }
}
