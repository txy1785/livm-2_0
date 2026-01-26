package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.FinanceCategoryCreateDTO;
import com.yct.livm.common.model.dto.FinanceCategoryUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceCategory;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 15:10
 * @Description: 财务分类Service接口
 */
public interface IFinanceCategoryService extends IService<FinanceCategory> {

    /**
     * 获取用户的所有分类列表
     *
     * @param userId 用户ID
     * @return 分类列表
     */
    List<FinanceCategory> listByUserId(Long userId);

    /**
     * 根据类型获取分类列表（收入或支出）
     * 前端可能经常会使用分类查询，所以这里单独写了一个，避免前端过滤，提高性能
     *
     * @param userId 用户ID
     * @param categoryType 分类类型：1-收入，2-支出
     * @return 分类列表
     */
    List<FinanceCategory> listByUserIdAndType(Long userId, Integer categoryType);

    /**
     * 创建分类
     *
     * @param categoryDTO 分类信息
     * @param userId 用户ID
     * @return 分类ID
     */
    Long createCategory(FinanceCategoryCreateDTO categoryDTO, Long userId);

    /**
     * 更新分类
     *
     * @param categoryDTO 分类信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean updateCategory(FinanceCategoryUpDateDTO categoryDTO, Long userId);

    /**
     * 删除分类（逻辑删除）
     *
     * @param categoryId 分类ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean deleteCategory(Long categoryId, Long userId);

    /**
     * 根据分类ID、用户ID获取分类对象
     * @param categoryId 分类ID
     * @param userId 用户ID
     * @return 分类对象
     */
    FinanceCategory getCategoryById(Long categoryId, Long userId);
}
