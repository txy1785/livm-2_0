package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.model.pojo.HealthSleep;
import com.yct.livm.web.front.mapper.HealthSleepMapper;
import com.yct.livm.web.front.service.IHealthSleepService;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 睡眠记录Service实现类
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 14:32
 * @Description:
 */
@Service
public class HealthSleepServiceImpl extends ServiceImpl<HealthSleepMapper, HealthSleep>
        implements IHealthSleepService {

    @Override
    public IPage<HealthSleep> pageSleepRecords(
            Page<HealthSleep> page,
            Long userId,
            LocalDate startDate,
            LocalDate endDate
    ) {
        LambdaQueryWrapper<HealthSleep> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthSleep::getUserId, userId)
                .eq(HealthSleep::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(HealthSleep::getSleepDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthSleep::getSleepDate, endDate);
        }

        wrapper.orderByDesc(HealthSleep::getSleepDate)
                .orderByDesc(HealthSleep::getCreateTime);

        return this.page(page, wrapper);
    }

    @Override
    public Long createSleepRecord(HealthSleep sleep, Long userId) {
        sleep.setUserId(userId);

        // TODO 校验睡眠区间是否合理（同一天内，新建记录的入睡时间不能大于上一次的起床时间）


        // - 统一计算逻辑 睡眠时长
        calculateSleepDuration(sleep);

        // 校验时间
        // - 确保起床时间晚于入睡时间
        // - 避免数据错误
        validateSleepTime(sleep);

        this.save(sleep);
        return sleep.getId();
    }

    @Override
    public boolean updateSleepRecord(HealthSleep sleep, Long userId) {
        // 权限校验
        HealthSleep existing = getSleepRecordById(sleep.getId(), userId);

        // 如果更新了时间，需要重新计算睡眠时长
        if (sleep.getBedtime() != null || sleep.getWakeTime() != null) {
            // 使用现有数据填充未更新的字段
            if (sleep.getBedtime() == null) {
                sleep.setBedtime(existing.getBedtime());
            }
            if (sleep.getWakeTime() == null) {
                sleep.setWakeTime(existing.getWakeTime());
            }
            calculateSleepDuration(sleep);
            validateSleepTime(sleep);
        }

        sleep.setUserId(userId);
        return this.updateById(sleep);
    }

    @Override
    public boolean deleteSleepRecord(Long sleepId, Long userId) {
        // 权限校验
        getSleepRecordById(sleepId, userId);
        return this.removeById(sleepId);
    }

    @Override
    public HealthSleep getSleepRecordById(Long sleepId, Long userId) {
        HealthSleep sleep = this.lambdaQuery()
                .eq(HealthSleep::getId, sleepId)
                .eq(HealthSleep::getDelFlag, 0)
                .one();

        if (sleep == null) {
            throw new BusinessException(ResultCode.HEALTH_SLEEP_NOT_FOUND);
        }
        if (!sleep.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.HEALTH_SLEEP_FORBIDDEN);
        }

        return sleep;
    }

    @Override
    public Double getAverageSleepDuration(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthSleep> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthSleep::getUserId, userId)
                .eq(HealthSleep::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(HealthSleep::getSleepDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthSleep::getSleepDate, endDate);
        }

        List<HealthSleep> records = this.list(wrapper);
        if (records.isEmpty()) {
            return 0.0;
        }

        // 为什么使用 stream？
        // - 代码简洁
        // - 易于理解
        double total = records.stream()
                .mapToInt(HealthSleep::getSleepDuration)
                .sum();

        return total / records.size();
    }

    @Override
    public Long countSleepRecords(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthSleep> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthSleep::getUserId, userId)
                .eq(HealthSleep::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(HealthSleep::getSleepDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthSleep::getSleepDate, endDate);
        }

        return this.count(wrapper);
    }

    @Override
    public Map<String, Integer> getSleepDurationByDate(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthSleep> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthSleep::getUserId, userId)
                .eq(HealthSleep::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(HealthSleep::getSleepDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthSleep::getSleepDate, endDate);
        }

        wrapper.orderByAsc(HealthSleep::getSleepDate);

        List<HealthSleep> records = this.list(wrapper);

        // 为什么使用 stream 分组？
        // - 代码简洁
        // - 性能好（一次遍历完成）
        return records.stream()
                .collect(Collectors.groupingBy(
                        sleep -> sleep.getSleepDate().format(DateTimeFormatter.ISO_LOCAL_DATE),
                        Collectors.collectingAndThen(
                                Collectors.toList(),
                                list -> list.get(0).getSleepDuration()  // 同一天只取第一条（理论上应该只有一条）
                        )
                ));
    }

    /**
     * 计算睡眠时长
     */
    private void calculateSleepDuration(HealthSleep sleep) {
        if (sleep.getBedtime() != null && sleep.getWakeTime() != null) {
            Duration duration = Duration.between(sleep.getBedtime(), sleep.getWakeTime());
            long minutes = duration.toMinutes();

            // 为什么需要校验？
            // - 确保时长为正数
            // - 避免跨天计算错误
            if (minutes < 0) {
                // 如果跨天，需要加上24小时
                minutes += 24 * 60;
            }

            sleep.setSleepDuration((int) minutes);
        }
    }

    /**
     * 校验睡眠时间
     *
     * 为什么需要校验？
     * - 确保起床时间晚于入睡时间（或跨天）
     * - 避免数据错误
     */
    private void validateSleepTime(HealthSleep sleep) {
        if (sleep.getBedtime() != null && sleep.getWakeTime() != null) {
            Duration duration = Duration.between(sleep.getBedtime(), sleep.getWakeTime());
            long minutes = duration.toMinutes();

            // 如果跨天，需要加上24小时
            if (minutes < 0) {
                minutes += 24 * 60;
            }

            // 睡眠时长应该在合理范围内（1分钟到24小时）
            if (minutes < 1 || minutes > 24 * 60) {
                throw new BusinessException(ResultCode.HEALTH_SLEEP_BAD_REQUEST);
            }
        }
    }
}
