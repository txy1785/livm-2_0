package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.constant.RedisConstant;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.TaskDTO;
import com.yct.livm.common.model.dto.TaskQueryDTO;
import com.yct.livm.common.model.dto.UpDataTaskDTO;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.common.model.vo.TodayTaskVO;
import com.yct.livm.common.utils.CacheService;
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
        // 1.获取今日开始时间
        LocalDateTime todayStart = LocalDate.now().atStartOfDay();
        // 2.获取今日结束时间
        LocalDateTime todayEnd = LocalDate.now().atTime(LocalTime.MAX);
        // 3.获取当前时间（判断是否预期）
        LocalDateTime now = LocalDateTime.now();

        // 4.构建查询条件：今日截止 + 已逾期 + 进行中
        LambdaQueryWrapper<Task> wrapper = new LambdaQueryWrapper<>();
        wrapper
                .eq(Task::getUserId, userId)
                .eq(Task::getDelFlag, 0) // 未删除
                .and(w -> w
                        // 条件1：今日截至（end_time在今天范围内）
                        .between(Task::getEndTime, todayStart, todayEnd)
                        // 条件2：已逾期（end_time < 当前时间 且 status != 2（已完成）—）
                        .or(w2 -> w2.lt(Task::getEndTime, now).ne(Task::getStatus, 2))
                        // 条件3：进行中
                        .or(w3 -> w3.eq(Task::getStatus, 1))
                )
                .orderByAsc(Task::getPriority) // 优先级升序（高优先级在前）
                .orderByAsc(Task::getEndTime); // 截止时间升序（早截止在前）

        List<Task> tasks = this.list(wrapper);

        // 5.转换为 VO，并计算是否逾期

        return tasks.stream().map(task -> {
            TodayTaskVO vo = new TodayTaskVO();
            BeanUtils.copyProperties(task, vo);

            // 计算是否预期：end_time < 当前时间 且 status != 2已完成
            // 意思是：过期了，但没完成就叫做逾期
            vo.setOverdue(task.getEndTime() != null
                    && task.getEndTime().isBefore(now)
                    && !task.getStatus().equals(2));

            // 设置任务名称
            vo.setTaskName(getTaskTypeName(task.getTaskType()));

            // 设置优先级名称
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
    public boolean updateTaskEndTime(Long id, LocalDateTime extendTime, Long userId) {
        Task oldTask = this.getTaskById(id, userId);
        Task task = new Task();
        task.setUserId(userId); // 确保用户id不能修改
        task.setId(id);

        // 判断延期时间
        // if (extendTime == null) {
        //     // 默认延期一天
        //     LocalDateTime defaultExtendTime = oldTask.getEndTime().plusDays(1);
        //     task.setEndTime(defaultExtendTime);
        //     return this.updateById(task);
        // }
        // if (extendTime.isBefore(oldTask.getEndTime())) {
        //     throw new BusinessException(ResultCode.BAD_REQUEST, "延期时间不能在截止时间之前");
        // }
        // task.setEndTime(extendTime);
        // return this.updateById(task);
        LocalDateTime newEndTime = extendTime.plusDays(1);
        task.setEndTime(newEndTime);
        // TODO 延期一天
        boolean result = this.updateById(task);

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
            wrapper.ge(Task::getStartTime, queryDTO.getStartTimeBegin());
        }
        if (queryDTO.getStartTimeEnd() != null) {
            wrapper.le(Task::getStartTime, queryDTO.getStartTimeEnd());
        }

        // 结束时间范围
        if (queryDTO.getEndTimeBegin() != null) {
            wrapper.ge(Task::getEndTime, queryDTO.getEndTimeBegin());
        }
        if (queryDTO.getEndTimeEnd() != null) {
            wrapper.le(Task::getEndTime, queryDTO.getEndTimeEnd());
        }

        // 只查询未删除的记录
        wrapper.eq(Task::getDelFlag, 0);

        return wrapper;
    }

    private TodayTaskVO toVO(Task pojo) {
        TodayTaskVO vo = new TodayTaskVO();
        BeanUtils.copyProperties(pojo, vo);
        return vo;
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
