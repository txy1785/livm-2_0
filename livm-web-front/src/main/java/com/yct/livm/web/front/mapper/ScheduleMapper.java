package com.yct.livm.web.front.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.Schedule;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDateTime;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/19 - 01 - 19 - 15:28
 * @Description:
 */
@Mapper
public interface ScheduleMapper extends BaseMapper<Schedule> {

    /**
     * 查询今日日程
     * 查询startTime在今天的所有日程
     */
    @Select("SELECT * FROM schedule WHERE user_id = #{userId} " +
            "AND del_flag = 0 " +
            "AND start_time >= #{todayStart} " +
            "AND start_time <= #{todayEnd}")
    List<Schedule> selectTodaySchedules(@Param("userId") Long userId,
                                         @Param("todayStart") LocalDateTime todayStart,
                                         @Param("todayEnd") LocalDateTime todayEnd);
}
