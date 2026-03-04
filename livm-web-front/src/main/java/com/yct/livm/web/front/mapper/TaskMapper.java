package com.yct.livm.web.front.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.Task;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDateTime;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:42
 * @Description:
 */
@Mapper
public interface TaskMapper extends BaseMapper<Task> {

    /**
     * 查询今日待办
     * 查询deadline在今天的所有待办
     */
    @Select("SELECT * FROM task WHERE user_id = #{userId} " +
            "AND del_flag = 0 " +
            "AND DATE(deadline) = DATE(#{todayStart})")
    List<Task> selectTodayTasks(@Param("userId") Long userId,
                                @Param("todayStart") LocalDateTime todayStart,
                                @Param("todayEnd") LocalDateTime todayEnd);

    /**
     * 查询已逾期待办
     * 查询deadline在今天之前且未完成的待办
     */
    @Select("SELECT * FROM task WHERE user_id = #{userId} " +
            "AND del_flag = 0 " +
            "AND status != 2 " +
            "AND deadline < #{todayStart}")
    List<Task> selectOverdueTasks(@Param("userId") Long userId,
                                  @Param("todayStart") LocalDateTime todayStart);
}
