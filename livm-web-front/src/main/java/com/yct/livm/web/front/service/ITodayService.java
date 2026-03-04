package com.yct.livm.web.front.service;

import com.yct.livm.common.model.vo.TodayOverviewVO;

/**
 * 今日概览服务接口
 */
public interface ITodayService {

    /**
     * 获取今日概览数据
     *
     * @param userId 用户ID
     * @return 今日概览数据
     */
    TodayOverviewVO getTodayOverview(Long userId);
}
