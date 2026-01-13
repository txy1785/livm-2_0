package com.yct.livm.web.front.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.Task;
import org.apache.ibatis.annotations.Mapper;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:42
 * @Description:
 */
@Mapper
public interface TaskMapper extends BaseMapper<Task> {
}
