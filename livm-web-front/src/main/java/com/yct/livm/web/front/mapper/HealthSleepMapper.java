package com.yct.livm.web.front.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.HealthSleep;
import org.apache.ibatis.annotations.Mapper;

/**
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:29
 * @Description: 睡眠记录Mapper
 */
@Mapper
public interface HealthSleepMapper extends BaseMapper<HealthSleep> {
}
