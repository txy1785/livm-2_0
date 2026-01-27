package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.FinanceBudgetCreateDTO;
import com.yct.livm.common.model.dto.FinanceBudgetUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceBudget;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IFinanceBudgetService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/27 - 01 - 27 - 13:38
 * @Description: 财务预算Controller
 */
@RestController
@RequestMapping("/front/finance/budgets")
public class FinanceBudgetController {

    @Autowired
    private IFinanceBudgetService budgetService;

    /**
     * 获取预算列表
     */
    @GetMapping
    public Result<List<FinanceBudget>> listBudgets(
            @RequestParam(required = false) Integer budgetYear,
            @RequestParam(required = false) Integer budgetMonth
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        List<FinanceBudget> budgets = budgetService.listByUserId(userId, budgetYear, budgetMonth);
        return Result.success(budgets);
    }

    /**
     * 获取预算详情
     */
    @GetMapping("/{id}")
    public Result<FinanceBudget> getBudget(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();

        FinanceBudget budget = budgetService.getBudgetById(id, userId);

        return Result.success(budget);
    }

    /**
     * 创建预算
     */
    @PostMapping
    public Result<Long> createBudget(@Valid @RequestBody FinanceBudgetCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Long budgetId = budgetService.createBudget(dto, userId);
        return Result.success(budgetId);
    }

    /**
     * 更新预算
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateBudget(
            @PathVariable Long id,
            @Valid @RequestBody FinanceBudgetUpDateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        dto.setId(id);

        boolean success = budgetService.updateBudget(dto, userId);
        return Result.success(success);
    }

    /**
     * 删除预算
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteBudget(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = budgetService.deleteBudget(id, userId);
        return Result.success(success);
    }
}
