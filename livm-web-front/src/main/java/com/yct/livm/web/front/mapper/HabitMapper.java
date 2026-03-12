package com.yct.livm.web.front.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.Habit;
import org.apache.ibatis.annotations.Mapper;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 用户习惯Mapper
 */
@Mapper
public interface HabitMapper extends BaseMapper<Habit> {
}
