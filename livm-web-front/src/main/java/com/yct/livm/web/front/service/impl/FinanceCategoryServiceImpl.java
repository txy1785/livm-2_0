package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.FinanceCategoryCreateDTO;
import com.yct.livm.common.model.dto.FinanceCategoryUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceCategory;
import com.yct.livm.web.front.mapper.FinanceAccountMapper;
import com.yct.livm.web.front.mapper.FinanceCategoryMapper;
import com.yct.livm.web.front.service.IFinanceCategoryService;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 15:13
 * @Description: 财务分类Service实现类
 */
@Service
public class FinanceCategoryServiceImpl extends ServiceImpl<FinanceCategoryMapper, FinanceCategory>
        implements IFinanceCategoryService {


    @Override
    public List<FinanceCategory> listByUserId(Long userId) {
        LambdaQueryWrapper<FinanceCategory> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceCategory::getUserId, userId)
                .eq(FinanceCategory::getDelFlag, 0)
                .orderByAsc(FinanceCategory::getSort)
                .orderByDesc(FinanceCategory::getCreateTime);
        return this.list(wrapper);
    }

    @Override
    public List<FinanceCategory> listByUserIdAndType(Long userId, Integer categoryType) {
        LambdaQueryWrapper<FinanceCategory> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceCategory::getUserId, userId)
                .eq(FinanceCategory::getCategoryType, categoryType)
                .eq(FinanceCategory::getDelFlag, 0)
                .orderByAsc(FinanceCategory::getSort)
                .orderByDesc(FinanceCategory::getCreateTime);
        return this.list(wrapper);
    }

    @Override
    public Long createCategory(FinanceCategoryCreateDTO categoryDTO, Long userId) {
        FinanceCategory category = new FinanceCategory();
        BeanUtils.copyProperties(categoryDTO, category);
        category.setUserId(userId);
        category.setSort(0);
        this.save(category);
        return category.getId();
    }

    @Override
    public boolean updateCategory(FinanceCategoryUpDateDTO categoryDTO, Long userId) {
        this.getCategoryById(categoryDTO.getId(), userId);

        FinanceCategory category = new FinanceCategory();
        BeanUtils.copyProperties(categoryDTO, category);

        category.setUserId(userId);

        boolean success = this.updateById(category);
        return success;
    }

    @Override
    public boolean deleteCategory(Long categoryId, Long userId) {

        this.getCategoryById(categoryId, userId);
        boolean success = this.removeById(categoryId);

        // TODO: 可以检查是否有记录使用此分类
        // 如果有，可以提示用户或阻止删除
        return success;
    }

    @Override
    public FinanceCategory getCategoryById(Long categoryId, Long userId) {

        FinanceCategory category = this.lambdaQuery()
                .eq(FinanceCategory::getId, categoryId)
                .eq(FinanceCategory::getDelFlag, 0)
                .one();
        if (category == null) {
            throw new BusinessException(ResultCode.FINANCE_CATEGORY_NOT_FOUND);
        }
        if (!category.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FINANCE_CATEGORY_FORBIDDEN);
        }

        return category;
    }
}
