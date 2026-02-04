package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.model.pojo.HealthExercise;
import com.yct.livm.web.front.mapper.HealthExerciseMapper;
import com.yct.livm.web.front.service.IHealthExerciseService;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 运动记录Service实现类
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 15:11
 * @Description:
 */
@Service
public class HealthExerciseServiceImpl
        extends ServiceImpl<HealthExerciseMapper, HealthExercise>
        implements IHealthExerciseService {

    @Override
    public IPage<HealthExercise> pageExerciseRecords(
            Page<HealthExercise> page,
            Long userId,
            Long exerciseTypeId,
            LocalDate startDate,
            LocalDate endDate
    ) {
        LambdaQueryWrapper<HealthExercise> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthExercise::getUserId, userId)
                .eq(HealthExercise::getDelFlag, 0);

        if (exerciseTypeId != null) {
            wrapper.eq(HealthExercise::getExerciseTypeId, exerciseTypeId);
        }
        if (startDate != null) {
            wrapper.ge(HealthExercise::getExerciseDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthExercise::getExerciseDate, endDate);
        }

        wrapper.orderByDesc(HealthExercise::getExerciseDate)
                .orderByDesc(HealthExercise::getCreateTime);

        return this.page(page, wrapper);
    }

    @Override
    public Long createExerciseRecord(HealthExercise exercise, Long userId) {
        exercise.setUserId(userId);

        // 如果提供了开始时间和结束时间，但没有提供时长，自动计算
        if (exercise.getDuration() == null
                && exercise.getStartTime() != null
                && exercise.getEndTime() != null) {
            calculateDuration(exercise);
        }

        // 校验时间
        if (exercise.getStartTime() != null && exercise.getEndTime() != null) {
            validateExerciseTime(exercise);
        }

        this.save(exercise);
        return exercise.getId();
    }

    @Override
    public boolean updateExerciseRecord(HealthExercise exercise, Long userId) {
        // 权限校验
        HealthExercise existing = getExerciseRecordById(exercise.getId(), userId);

        // 如果更新了时间，需要重新计算时长
        if (exercise.getStartTime() != null || exercise.getEndTime() != null) {
            if (exercise.getStartTime() == null) {
                exercise.setStartTime(existing.getStartTime());
            }
            if (exercise.getEndTime() == null) {
                exercise.setEndTime(existing.getEndTime());
            }
            if (exercise.getDuration() == null) {
                calculateDuration(exercise);
            }
            validateExerciseTime(exercise);
        }

        exercise.setUserId(userId);
        return this.updateById(exercise);
    }

    @Override
    public boolean deleteExerciseRecord(Long exerciseId, Long userId) {
        // 权限校验
        getExerciseRecordById(exerciseId, userId);
        return this.removeById(exerciseId);
    }

    @Override
    public HealthExercise getExerciseRecordById(Long exerciseId, Long userId) {
        HealthExercise exercise = this.lambdaQuery()
                .eq(HealthExercise::getId, exerciseId)
                .eq(HealthExercise::getDelFlag, 0)
                .one();

        if (exercise == null) {
            throw new BusinessException(ResultCode.HEALTH_EXERCISE_NOT_FOUND);
        }
        if (!exercise.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.HEALTH_EXERCISE_FORBIDDEN);
        }

        return exercise;
    }

    @Override
    public Integer getTotalExerciseDuration(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthExercise> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthExercise::getUserId, userId)
                .eq(HealthExercise::getDelFlag, 0)
                .isNotNull(HealthExercise::getDuration);

        if (startDate != null) {
            wrapper.ge(HealthExercise::getExerciseDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthExercise::getExerciseDate, endDate);
        }

        List<HealthExercise> records = this.list(wrapper);
        return records.stream()
                .mapToInt(exercise -> exercise.getDuration() != null ? exercise.getDuration() : 0)
                .sum();
    }

    @Override
    public Integer getTotalCalories(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthExercise> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthExercise::getUserId, userId)
                .eq(HealthExercise::getDelFlag, 0)
                .isNotNull(HealthExercise::getCalories);

        if (startDate != null) {
            wrapper.ge(HealthExercise::getExerciseDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthExercise::getExerciseDate, endDate);
        }

        List<HealthExercise> records = this.list(wrapper);
        return records.stream()
                .mapToInt(exercise -> exercise.getCalories() != null ? exercise.getCalories() : 0)
                .sum();
    }

    @Override
    public Map<Long, Long> getExerciseCountByType(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthExercise> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthExercise::getUserId, userId)
                .eq(HealthExercise::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(HealthExercise::getExerciseDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthExercise::getExerciseDate, endDate);
        }

        List<HealthExercise> records = this.list(wrapper);

        return records.stream()
                .collect(Collectors.groupingBy(
                        HealthExercise::getExerciseTypeId,
                        Collectors.counting()
                ));
    }

    @Override
    public Map<String, Integer> getExerciseDurationByDate(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<HealthExercise> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthExercise::getUserId, userId)
                .eq(HealthExercise::getDelFlag, 0)
                .isNotNull(HealthExercise::getDuration);

        if (startDate != null) {
            wrapper.ge(HealthExercise::getExerciseDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(HealthExercise::getExerciseDate, endDate);
        }

        wrapper.orderByAsc(HealthExercise::getExerciseDate);

        List<HealthExercise> records = this.list(wrapper);

        // 按日期分组，累加同一天的运动时长
        return records.stream()
                .collect(Collectors.groupingBy(
                        exercise -> exercise.getExerciseDate().format(DateTimeFormatter.ISO_LOCAL_DATE),
                        Collectors.summingInt(exercise -> exercise.getDuration() != null ? exercise.getDuration() : 0)
                ));
    }

    /**
     * 计算运动时长
     */
    private void calculateDuration(HealthExercise exercise) {
        if (exercise.getStartTime() != null && exercise.getEndTime() != null) {
            Duration duration = Duration.between(exercise.getStartTime(), exercise.getEndTime());
            long minutes = duration.toMinutes();

            if (minutes < 0) {
                throw new BusinessException(ResultCode.HEALTH_EXERCISE_BAD_REQUEST, "结束时间必须晚于开始时间");
            }

            exercise.setDuration((int) minutes);
        }
    }

    /**
     * 校验运动时间
     */
    private void validateExerciseTime(HealthExercise exercise) {
        if (exercise.getStartTime() != null && exercise.getEndTime() != null) {
            Duration duration = Duration.between(exercise.getStartTime(), exercise.getEndTime());
            long minutes = duration.toMinutes();

            if (minutes < 0) {
                throw new BusinessException(ResultCode.HEALTH_EXERCISE_BAD_REQUEST, "结束时间必须晚于开始时间");
            }

            // 运动时长应该在合理范围内（1分钟到24小时）
            if (minutes < 1 || minutes > 24 * 60) {
                throw new BusinessException(ResultCode.HEALTH_EXERCISE_BAD_REQUEST, "运动时长不在合理范围内");
            }
        }
    }
}
