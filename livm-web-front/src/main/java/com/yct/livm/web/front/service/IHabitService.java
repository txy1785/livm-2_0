package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.HabitCreateDTO;
import com.yct.livm.common.model.dto.HabitUpdateDTO;
import com.yct.livm.common.model.pojo.Habit;
import com.yct.livm.common.model.vo.HabitCheckinOverviewVO;
import com.yct.livm.common.model.vo.HabitStatsVO;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯服务接口
 */
public interface IHabitService extends IService<Habit> {

    /**
     * 习惯打卡概览
     */
    HabitCheckinOverviewVO getHabitOverview(Long userId);

    /**
     * 创建习惯
     */
    Long createHabit(HabitCreateDTO dto, Long userId);

    /**
     * 更新习惯
     */
    boolean updateHabit(HabitUpdateDTO dto, Long userId);

    /**
     * 删除习惯
     */
    boolean deleteHabit(Long id, Long userId);

    /**
     * 获取习惯统计
     */
    HabitStatsVO getHabitStats(Long userId);
}
