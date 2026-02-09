package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.pojo.HealthWeight;
import com.yct.livm.web.front.mapper.HealthWeightMapper;
import com.yct.livm.web.front.service.IHealthWeightService;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/2/8
 * @Description: 体重记录Service实现类
 */
@Service
public class HealthWeightServiceImpl extends ServiceImpl<HealthWeightMapper, HealthWeight>
        implements IHealthWeightService {

    @Override
    public IPage<HealthWeight> pageWeightRecords(Page<HealthWeight> page, Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthWeight> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthWeight::getUserId, userId)
                .eq(HealthWeight::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(HealthWeight::getRecordDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthWeight::getRecordDate, endDate);
        }

        wrapper.orderByDesc(HealthWeight::getRecordDate)
                .orderByDesc(HealthWeight::getCreateTime);

        return this.page(page, wrapper);
    }

    @Override
    public HealthWeight getWeightRecordById(Long id, Long userId) {
        HealthWeight weight = this.lambdaQuery()
                .eq(HealthWeight::getId, id)
                .eq(HealthWeight::getDelFlag, 0)
                .one();

        if (weight == null) {
            throw new BusinessException(ResultCode.NOT_FOUND, "体重记录不存在");
        }
        if (!weight.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FORBIDDEN, "无权访问该记录");
        }

        return weight;
    }

    @Override
    public Long createWeightRecord(HealthWeight weight, Long userId) {
        weight.setUserId(userId);
        this.save(weight);
        return weight.getId();
    }

    @Override
    public boolean updateWeightRecord(HealthWeight weight, Long userId) {
        // 验证记录是否存在且属于当前用户
        getWeightRecordById(weight.getId(), userId);
        weight.setUserId(userId);
        return this.updateById(weight);
    }

    @Override
    public boolean deleteWeightRecord(Long id, Long userId) {
        // 验证记录是否存在且属于当前用户
        getWeightRecordById(id, userId);
        return this.removeById(id);
    }

    @Override
    public BigDecimal getLatestWeight(Long userId) {
        HealthWeight latest = this.lambdaQuery()
                .eq(HealthWeight::getUserId, userId)
                .eq(HealthWeight::getDelFlag, 0)
                .orderByDesc(HealthWeight::getRecordDate)
                .orderByDesc(HealthWeight::getCreateTime)
                .last("LIMIT 1")
                .one();

        return latest != null ? latest.getWeight() : null;
    }

    @Override
    public BigDecimal getAverageWeight(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthWeight> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthWeight::getUserId, userId)
                .eq(HealthWeight::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(HealthWeight::getRecordDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthWeight::getRecordDate, endDate);
        }

        List<HealthWeight> records = this.list(wrapper);
        if (records.isEmpty()) {
            return null;
        }

        BigDecimal sum = records.stream()
                .map(HealthWeight::getWeight)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        return sum.divide(BigDecimal.valueOf(records.size()), 2, RoundingMode.HALF_UP);
    }

    @Override
    public Map<String, BigDecimal> getWeightTrendByDate(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthWeight> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthWeight::getUserId, userId)
                .eq(HealthWeight::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(HealthWeight::getRecordDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthWeight::getRecordDate, endDate);
        }

        wrapper.orderByAsc(HealthWeight::getRecordDate);

        List<HealthWeight> records = this.list(wrapper);

        return records.stream()
                .collect(Collectors.toMap(
                        record -> record.getRecordDate().toString(),
                        HealthWeight::getWeight,
                        (v1, v2) -> v1 // 如果同一天有多条记录，取第一条
                ));
    }

    @Override
    public Map<String, Object> getWeightGoalProgress(Long userId, BigDecimal targetWeight) {
        BigDecimal latestWeight = getLatestWeight(userId);
        if (latestWeight == null || targetWeight == null) {
            return null;
        }

        BigDecimal difference = latestWeight.subtract(targetWeight);
        BigDecimal progress = BigDecimal.ZERO;

        // 计算进度（假设目标是从当前体重到目标体重）
        // 这里简化处理，实际可以根据具体需求调整
        if (difference.compareTo(BigDecimal.ZERO) > 0) {
            // 需要减重
            BigDecimal totalChange = latestWeight.subtract(targetWeight);
            progress = totalChange.divide(latestWeight, 4, RoundingMode.HALF_UP)
                    .multiply(BigDecimal.valueOf(100));
        } else if (difference.compareTo(BigDecimal.ZERO) < 0) {
            // 需要增重
            BigDecimal totalChange = targetWeight.subtract(latestWeight);
            progress = totalChange.divide(targetWeight, 4, RoundingMode.HALF_UP)
                    .multiply(BigDecimal.valueOf(100));
        } else {
            progress = BigDecimal.valueOf(100);
        }

        Map<String, Object> result = new HashMap<>();
        result.put("currentWeight", latestWeight);
        result.put("targetWeight", targetWeight);
        result.put("difference", difference.abs());
        result.put("progress", progress.setScale(2, RoundingMode.HALF_UP));
        result.put("isAchieved", difference.compareTo(BigDecimal.ZERO) == 0);

        return result;
    }
}
