package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.model.pojo.Task;
import com.yct.livm.web.front.mapper.TaskMapper;
import com.yct.livm.web.front.service.ITaskService;
import org.springframework.stereotype.Service;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:04
 * @Description:
 */
@Service
public class TaskServiceImpl extends ServiceImpl<TaskMapper, Task> implements ITaskService {
}
