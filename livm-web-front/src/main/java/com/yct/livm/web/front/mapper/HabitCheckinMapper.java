package com.yct.livm.web.front.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.HabitCheckin;
import org.apache.ibatis.annotations.Mapper;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯打卡Mapper
 */
@Mapper
public interface HabitCheckinMapper extends BaseMapper<HabitCheckin> {
}
