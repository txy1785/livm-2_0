package com.yct.livm.web.front.service;

import com.yct.livm.common.model.vo.DashboardSummaryVO;

/**
 * @Author: Gx
 * @Date: 2026/1/23 - 01 - 23 - 16:48
 * @Description: 仪表盘服务接口
 */
public interface IDashboardService {

    /**
     * 获取仪表盘汇总数据
     * @param userId 用户ID
     * @return 仪表盘汇总数据
     */
    DashboardSummaryVO getSummary(Long userId);

}
