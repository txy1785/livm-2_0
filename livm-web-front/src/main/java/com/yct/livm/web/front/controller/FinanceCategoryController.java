package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.FinanceCategoryCreateDTO;
import com.yct.livm.common.model.dto.FinanceCategoryUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceCategory;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IFinanceCategoryService;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/27 - 01 - 27 - 10:02
 * @Description: 财务分类Controller
 */
@RestController
@RequestMapping("/front/finance/categories")
public class FinanceCategoryController {

    @Autowired
    private IFinanceCategoryService categoryService;

    /**
     * 获取分类列表
     */
    @GetMapping
    public Result<List<FinanceCategory>> listCategories() {
        Long userId = SecurityUtils.requireCurrentUserId();
        List<FinanceCategory> categories = categoryService.listByUserId(userId);
        return Result.success(categories);
    }

    /**
     * 根据类型获取分类列表
     *
     * 为什么使用查询参数而不是路径变量？
     * - categoryType 是筛选条件，不是资源标识
     * - 查询参数更灵活，可以组合多个条件
     */
    @GetMapping("/by-type")
    public Result<List<FinanceCategory>> listCategoriesByType(
            @RequestParam Integer categoryType
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        List<FinanceCategory> categories = categoryService.listByUserIdAndType(userId, categoryType);
        return Result.success(categories);
    }

    /**
     * 获取分类详情
     */
    @GetMapping("/{id}")
    public Result<FinanceCategory> getCategory(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();

        FinanceCategory category = categoryService.getCategoryById(userId, id);

        return Result.success(category);
    }

    /**
     * 创建分类
     */
    @PostMapping
    public Result<Long> createCategory(@Valid @RequestBody FinanceCategoryCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Long categoryId = categoryService.createCategory(dto, userId);
        return Result.success(categoryId);
    }

    /**
     * 更新分类
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateCategory(
            @PathVariable Long id,
            @Valid @RequestBody FinanceCategoryUpDateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        dto.setId(id);
        boolean success = categoryService.updateCategory(dto, userId);
        return Result.success(success);
    }

    /**
     * 删除分类
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteCategory(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = categoryService.deleteCategory(id, userId);
        return Result.success(success);
    }
}
