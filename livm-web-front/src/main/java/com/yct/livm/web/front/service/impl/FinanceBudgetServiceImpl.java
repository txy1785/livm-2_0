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

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 18:15
 * @Description: 财务预算Service实现类
 */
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
    public Long createBudget(FinanceBudgetCreateDTO budgetCreateDTO, Long userId) {

        FinanceBudget budget = new FinanceBudget();

        // 复制属性
        BeanUtils.copyProperties(budgetCreateDTO, budget);

        budget.setUserId(userId);

        // 年度预算时，budgetMonth 应该为 NULL
        if (budget.getBudgetType() == 2 && budget.getBudgetMonth() != null) {
            budget.setBudgetMonth(null);
        }

        this.save(budget);
        return budget.getId();
    }

    @Override
    public boolean updateBudget(FinanceBudgetUpDateDTO budgetUpDateDTO, Long userId) {

        this.getBudgetById(budgetUpDateDTO.getId(), userId);

        FinanceBudget budget = new FinanceBudget();
        BeanUtils.copyProperties(budgetUpDateDTO, budget);

        budget.setUserId(userId);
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
