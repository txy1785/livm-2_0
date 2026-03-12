package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.HabitCheckinCreateDTO;
import com.yct.livm.common.model.pojo.HabitCheckin;
import com.yct.livm.common.model.vo.HabitCheckinDateVO;

import java.time.LocalDate;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/3/11
 * @Description: 习惯打卡服务接口
 */
public interface IHabitCheckinService extends IService<HabitCheckin> {

    /**
     * 打卡
     */
    Long createCheckin(HabitCheckinCreateDTO dto, Long userId);

    /**
     * 删除打卡
     */
    boolean deleteCheckin(Long id, Long userId);

    /**
     * 查询习惯在范围内打卡日期
     */
    List<HabitCheckinDateVO> listCheckinDates(Long habitId, Long userId, LocalDate startDate, LocalDate endDate);
}
