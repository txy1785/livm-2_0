package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.FinanceBudgetCreateDTO;
import com.yct.livm.common.model.dto.FinanceBudgetUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceBudget;
import com.yct.livm.web.front.mapper.FinanceBudgetMapper;
import com.yct.livm.web.front.service.IFinanceBudgetService;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 18:15
 * @Description: 财务预算Service实现类
 */
@Service
public class FinanceBudgetServiceImpl extends ServiceImpl<FinanceBudgetMapper, FinanceBudget>
        implements IFinanceBudgetService {
    @Override
    public List<FinanceBudget> listByUserId(Long userId, Integer budgetYear, Integer budgetMonth) {
        LambdaQueryWrapper<FinanceBudget> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceBudget::getUserId, userId)
                .eq(FinanceBudget::getDelFlag, 0);

        if (budgetYear != null) {
            wrapper.eq(FinanceBudget::getBudgetYear, budgetYear);
        }
        if (budgetMonth != null) {
            wrapper.eq(FinanceBudget::getBudgetMonth, budgetMonth);
        }

        wrapper.orderByDesc(FinanceBudget::getBudgetYear)
                .orderByDesc(FinanceBudget::getBudgetMonth)
                .orderByDesc(FinanceBudget::getCreateTime);

        return this.list(wrapper);
    }

    @Override
    public FinanceBudget findByMount(Integer budgetMonth, Long userId) {
        if (budgetMonth == null) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "月份不能为空");
        }
        if (budgetMonth < 1 || budgetMonth > 12) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "月份不符合格式（1~12）");
        }
        return this.lambdaQuery()
                .eq(FinanceBudget::getUserId, userId)
                .eq(FinanceBudget::getBudgetMonth, budgetMonth)
                .eq(FinanceBudget::getDelFlag, 0)
                .orderByDesc(FinanceBudget::getBudgetYear)
                .orderByDesc(FinanceBudget::getCreateTime)
                .last("LIMIT 1")
                .one();
    }

    @Override
    public Long createBudget(FinanceBudgetCreateDTO budgetCreateDTO, Long userId) {

        FinanceBudget budget = new FinanceBudget();

        // 复制属性
        BeanUtils.copyProperties(budgetCreateDTO, budget);

        budget.setUserId(userId);

        // 业务校验：预算类型、月份合法性（放在业务层，避免规则分散在 Controller/前端）
        if (budget.getBudgetType() == null || (budget.getBudgetType() != 1 && budget.getBudgetType() != 2)) {
            throw new BusinessException(ResultCode.FINANCE_BUDGET_BAD_REQUEST, "预算类型不合法（仅支持：1-月度，2-年度）");
        }

        // 月度预算：必须有月份，且 1~12
        if (budget.getBudgetType() == 1) {
            Integer month = budget.getBudgetMonth();
            if (month == null || month < 1 || month > 12) {
                throw new BusinessException(ResultCode.FINANCE_BUDGET_BAD_REQUEST, "月预算时，月份不符合格式（1~12）");
            }
        }

        // 年度预算：月份必须为 NULL（如果前端传了，后端强制清空，避免脏数据）
        if (budget.getBudgetType() == 2) {
            budget.setBudgetMonth(null);
        }

        this.save(budget);
        return budget.getId();
    }

    @Override
    public boolean updateBudget(FinanceBudgetUpDateDTO budgetUpDateDTO, Long userId) {

        FinanceBudget existing = this.getBudgetById(budgetUpDateDTO.getId(), userId);

        // 说明：你这里用了 UpDateDTO（允许部分字段为空），因此校验要以“最终值”为准
        Integer finalType = budgetUpDateDTO.getBudgetType() != null ? budgetUpDateDTO.getBudgetType() : existing.getBudgetType();
        Integer finalMonth = budgetUpDateDTO.getBudgetMonth() != null ? budgetUpDateDTO.getBudgetMonth() : existing.getBudgetMonth();

        if (finalType == null || (finalType != 1 && finalType != 2)) {
            throw new BusinessException(ResultCode.FINANCE_BUDGET_BAD_REQUEST, "预算类型不合法（仅支持：1-月度，2-年度）");
        }

        // 年度预算 <-> 月度预算 的规则校验
        // - 月度预算：必须有月份且 1~12
        // - 年度预算：月份必须为 NULL
        if (finalType == 1) {
            if (finalMonth == null || finalMonth < 1 || finalMonth > 12) {
                throw new BusinessException(ResultCode.FINANCE_BUDGET_BAD_REQUEST, "月预算时，月份不符合格式（1~12）");
            }
        } else {
            // finalType == 2
            finalMonth = null;
        }

        FinanceBudget budget = new FinanceBudget();
        BeanUtils.copyProperties(budgetUpDateDTO, budget);

        budget.setUserId(userId);
        // 如果最终是年度预算，则强制清空月份，避免 updateById 留下错误月份
        if (finalType == 2) {
            budget.setBudgetMonth(null);
        }
        return this.updateById(budget);
    }

    @Override
    public boolean deleteBudget(Long budgetId, Long userId) {
        this.getBudgetById(budgetId, userId);

        return this.removeById(budgetId);
    }

    @Override
    public FinanceBudget getBudgetById(Long budgetId, Long userId) {
        FinanceBudget budget = this.lambdaQuery()
                .eq(FinanceBudget::getId, budgetId)
                .eq(FinanceBudget::getDelFlag, 0)
                .one();

        if (budget == null) {
            throw new BusinessException(ResultCode.FINANCE_BUDGET_NOT_FOUND);
        }
        if (!budget.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FINANCE_BUDGET_FORBIDDEN);
        }
        return budget;
    }
}
