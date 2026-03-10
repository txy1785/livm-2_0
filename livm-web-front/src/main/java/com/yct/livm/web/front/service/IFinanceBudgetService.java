package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.FinanceBudgetCreateDTO;
import com.yct.livm.common.model.dto.FinanceBudgetUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceBudget;
import com.yct.livm.common.model.pojo.FinanceRecord;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 18:08
 * @Description: 财务预算Service接口
 */
public interface IFinanceBudgetService extends IService<FinanceBudget> {
    /**
     * 获取用户的预算列表
     *
     * @param userId 用户ID
     * @param budgetYear 年份（可选）
     * @param budgetMonth 月份（可选）
     * @return 预算列表
     */
    List<FinanceBudget> listByUserId(Long userId, Integer budgetYear, Integer budgetMonth);

    /**
     * 查询本月预算
     * @param budgetMonth
     * @return
     */
    FinanceBudget findByMount(Integer budgetMonth, Long userId);

    /**
     * 创建预算
     *
     * @param budgetCreateDTO 预算信息
     * @param userId 用户ID
     * @return 预算ID
     */
    Long createBudget(FinanceBudgetCreateDTO budgetCreateDTO, Long userId);

    /**
     * 更新预算
     *
     * @param budgetUpDateDTO 预算信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean updateBudget(FinanceBudgetUpDateDTO budgetUpDateDTO, Long userId);

    /**
     * 删除预算（逻辑删除）
     *
     * @param budgetId 预算ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean deleteBudget(Long budgetId, Long userId);

    /**
     * 根据预算ID获取预算
     * @param budgetId 预算ID
     * @param userId 用户ID
     * @return 预算对象
     */
    FinanceBudget getBudgetById(Long budgetId, Long userId);
}
