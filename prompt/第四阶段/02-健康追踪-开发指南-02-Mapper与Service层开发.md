# 健康追踪模块开发指南 - 02：Mapper 与 Service 层开发

> 本文档是健康追踪模块的第二部分，主要完成 Mapper 接口和 Service 业务逻辑层的开发

---

## 📋 本阶段目标

1. 创建 Mapper 接口（数据访问层）
2. 创建 Service 接口和实现类（业务逻辑层）
3. 实现睡眠记录和运动记录的 CRUD 操作
4. 实现数据统计和分析方法
5. 理解为什么这样设计

---

## 🏗️ 架构说明

### 为什么采用 Mapper + Service 两层架构？

1. **职责分离**：
   - Mapper：只负责数据库操作（CRUD）
   - Service：负责业务逻辑（数据校验、计算、统计等）

2. **易于测试**：
   - Service 层可以 Mock Mapper，方便单元测试
   - 业务逻辑和数据库操作分离

3. **易于维护**：
   - 业务逻辑变更不影响 Mapper
   - 数据库变更不影响 Service

---

## 📁 文件位置说明

### Mapper 接口
- 位置：`livm-common/src/main/java/com/yct/livm/common/mapper/`
- 命名：`HealthSleepMapper.java`、`HealthExerciseMapper.java`、`HealthExerciseTypeMapper.java`

### Service 接口
- 位置：`livm-common/src/main/java/com/yct/livm/common/service/`
- 命名：`IHealthSleepService.java`、`IHealthExerciseService.java`、`IHealthExerciseTypeService.java`

### Service 实现类
- 位置：`livm-web-front/src/main/java/com/yct/livm/web/front/service/`
- 命名：`HealthSleepServiceImpl.java`、`HealthExerciseServiceImpl.java`、`HealthExerciseTypeServiceImpl.java`

---

## 1️⃣ 睡眠记录管理（HealthSleep）

### 1.1 Mapper 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/mapper/HealthSleepMapper.java`

```java
package com.yct.livm.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.HealthSleep;
import org.apache.ibatis.annotations.Mapper;

/**
 * 睡眠记录Mapper
 * 
 * @author Gx
 * @date 2026-01-27
 */
@Mapper
public interface HealthSleepMapper extends BaseMapper<HealthSleep> {
}
```

---

### 1.2 Service 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/service/IHealthSleepService.java`

```java
package com.yct.livm.common.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.HealthSleep;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * 睡眠记录Service接口
 * 
 * @author Gx
 * @date 2026-01-27
 */
public interface IHealthSleepService extends IService<HealthSleep> {
    
    /**
     * 分页查询睡眠记录
     * 
     * @param page 分页对象
     * @param userId 用户ID
     * @param startDate 开始日期（可选，用于筛选 sleep_date >= startDate）
     * @param endDate 结束日期（可选，用于筛选 sleep_date <= endDate）
     * @return 分页结果
     */
    IPage<HealthSleep> pageSleepRecords(
            Page<HealthSleep> page,
            Long userId,
            LocalDate startDate,
            LocalDate endDate
    );
    
    /**
     * 创建睡眠记录
     * 
     * @param sleep 睡眠记录信息（不包含 user_id 和 sleep_duration）
     * @param userId 用户ID（由后端获取）
     * @return 睡眠记录ID
     */
    Long createSleepRecord(HealthSleep sleep, Long userId);
    
    /**
     * 更新睡眠记录
     * 
     * @param sleep 睡眠记录信息
     * @param userId 用户ID（用于权限校验）
     * @return 是否成功
     */
    boolean updateSleepRecord(HealthSleep sleep, Long userId);
    
    /**
     * 删除睡眠记录（逻辑删除）
     * 
     * @param sleepId 睡眠记录ID
     * @param userId 用户ID（用于权限校验）
     * @return 是否成功
     */
    boolean deleteSleepRecord(Long sleepId, Long userId);
    
    /**
     * 根据ID获取睡眠记录
     * 
     * @param sleepId 睡眠记录ID
     * @param userId 用户ID（用于权限校验）
     * @return 睡眠记录
     */
    HealthSleep getSleepRecordById(Long sleepId, Long userId);
    
    /**
     * 统计平均睡眠时长
     * 
     * @param userId 用户ID
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 平均睡眠时长（分钟）
     */
    Double getAverageSleepDuration(Long userId, LocalDate startDate, LocalDate endDate);
    
    /**
     * 统计睡眠记录数量
     * 
     * @param userId 用户ID
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 记录数量
     */
    Long countSleepRecords(Long userId, LocalDate startDate, LocalDate endDate);
    
    /**
     * 按日期统计睡眠时长（用于图表展示）
     * 
     * @param userId 用户ID
     * @param startDate 开始日期
     * @param endDate 结束日期
     * @return Map<日期字符串, 睡眠时长（分钟）>
     */
    Map<String, Integer> getSleepDurationByDate(Long userId, LocalDate startDate, LocalDate endDate);
}
```

---

### 1.3 Service 实现类

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/service/HealthSleepServiceImpl.java`

```java
package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.mapper.HealthSleepMapper;
import com.yct.livm.common.model.pojo.HealthSleep;
import com.yct.livm.common.service.IHealthSleepService;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 睡眠记录Service实现类
 * 
 * @author Gx
 * @date 2026-01-27
 */
@Service
public class HealthSleepServiceImpl 
        extends ServiceImpl<HealthSleepMapper, HealthSleep> 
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
        
        // 为什么在这里计算睡眠时长？
        // - 避免前端计算错误
        // - 后端计算更可靠
        // - 统一计算逻辑
        calculateSleepDuration(sleep);
        
        // 为什么需要校验时间？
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
     * 
     * 为什么单独写一个方法？
     * - 代码复用：创建和更新都需要计算
     * - 易于维护：计算逻辑集中管理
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
                throw new BusinessException(ResultCode.HEALTH_SLEEP_BAD_REQUEST, "睡眠时长不在合理范围内");
            }
        }
    }
}
```

**关键点说明：**
1. **自动计算睡眠时长**：通过 `bedtime` 和 `wakeTime` 自动计算
2. **时间校验**：确保时间合理
3. **统计方法**：使用 stream API 进行数据统计

---

## 2️⃣ 运动类型管理（HealthExerciseType）

### 2.1 Mapper 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/mapper/HealthExerciseTypeMapper.java`

```java
package com.yct.livm.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.HealthExerciseType;
import org.apache.ibatis.annotations.Mapper;

/**
 * 运动类型Mapper
 * 
 * @author Gx
 * @date 2026-01-27
 */
@Mapper
public interface HealthExerciseTypeMapper extends BaseMapper<HealthExerciseType> {
}
```

---

### 2.2 Service 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/service/IHealthExerciseTypeService.java`

```java
package com.yct.livm.common.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.HealthExerciseType;

import java.util.List;

/**
 * 运动类型Service接口
 * 
 * @author Gx
 * @date 2026-01-27
 */
public interface IHealthExerciseTypeService extends IService<HealthExerciseType> {
    
    /**
     * 获取所有运动类型列表
     * 
     * 为什么不需要 user_id？
     * - 运动类型是系统级的，所有用户共享
     * - 不需要按用户筛选
     * 
     * @return 运动类型列表
     */
    List<HealthExerciseType> listAllTypes();
}
```

---

### 2.3 Service 实现类

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/service/HealthExerciseTypeServiceImpl.java`

```java
package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.mapper.HealthExerciseTypeMapper;
import com.yct.livm.common.model.pojo.HealthExerciseType;
import com.yct.livm.common.service.IHealthExerciseTypeService;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 运动类型Service实现类
 * 
 * @author Gx
 * @date 2026-01-27
 */
@Service
public class HealthExerciseTypeServiceImpl 
        extends ServiceImpl<HealthExerciseTypeMapper, HealthExerciseType> 
        implements IHealthExerciseTypeService {
    
    @Override
    public List<HealthExerciseType> listAllTypes() {
        LambdaQueryWrapper<HealthExerciseType> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthExerciseType::getDelFlag, 0)
               .orderByAsc(HealthExerciseType::getSort)
               .orderByDesc(HealthExerciseType::getCreateTime);
        return this.list(wrapper);
    }
}
```

---

## 3️⃣ 运动记录管理（HealthExercise）

### 3.1 Mapper 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/mapper/HealthExerciseMapper.java`

```java
package com.yct.livm.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.HealthExercise;
import org.apache.ibatis.annotations.Mapper;

/**
 * 运动记录Mapper
 * 
 * @author Gx
 * @date 2026-01-27
 */
@Mapper
public interface HealthExerciseMapper extends BaseMapper<HealthExercise> {
}
```

---

### 3.2 Service 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/service/IHealthExerciseService.java`

```java
package com.yct.livm.common.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.HealthExercise;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * 运动记录Service接口
 * 
 * @author Gx
 * @date 2026-01-27
 */
public interface IHealthExerciseService extends IService<HealthExercise> {
    
    /**
     * 分页查询运动记录
     * 
     * @param page 分页对象
     * @param userId 用户ID
     * @param exerciseTypeId 运动类型ID（可选）
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 分页结果
     */
    IPage<HealthExercise> pageExerciseRecords(
            Page<HealthExercise> page,
            Long userId,
            Long exerciseTypeId,
            LocalDate startDate,
            LocalDate endDate
    );
    
    /**
     * 创建运动记录
     * 
     * @param exercise 运动记录信息
     * @param userId 用户ID
     * @return 运动记录ID
     */
    Long createExerciseRecord(HealthExercise exercise, Long userId);
    
    /**
     * 更新运动记录
     * 
     * @param exercise 运动记录信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean updateExerciseRecord(HealthExercise exercise, Long userId);
    
    /**
     * 删除运动记录（逻辑删除）
     * 
     * @param exerciseId 运动记录ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean deleteExerciseRecord(Long exerciseId, Long userId);
    
    /**
     * 根据ID获取运动记录
     * 
     * @param exerciseId 运动记录ID
     * @param userId 用户ID
     * @return 运动记录
     */
    HealthExercise getExerciseRecordById(Long exerciseId, Long userId);
    
    /**
     * 统计总运动时长
     * 
     * @param userId 用户ID
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 总运动时长（分钟）
     */
    Integer getTotalExerciseDuration(Long userId, LocalDate startDate, LocalDate endDate);
    
    /**
     * 统计总消耗卡路里
     * 
     * @param userId 用户ID
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 总消耗卡路里
     */
    Integer getTotalCalories(Long userId, LocalDate startDate, LocalDate endDate);
    
    /**
     * 按运动类型统计运动次数
     * 
     * @param userId 用户ID
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return Map<运动类型ID, 运动次数>
     */
    Map<Long, Long> getExerciseCountByType(Long userId, LocalDate startDate, LocalDate endDate);
    
    /**
     * 按日期统计运动时长（用于图表展示）
     * 
     * @param userId 用户ID
     * @param startDate 开始日期
     * @param endDate 结束日期
     * @return Map<日期字符串, 运动时长（分钟）>
     */
    Map<String, Integer> getExerciseDurationByDate(Long userId, LocalDate startDate, LocalDate endDate);
}
```

---

### 3.3 Service 实现类

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/service/HealthExerciseServiceImpl.java`

```java
package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.mapper.HealthExerciseMapper;
import com.yct.livm.common.model.pojo.HealthExercise;
import com.yct.livm.common.service.IHealthExerciseService;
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
 * @author Gx
 * @date 2026-01-27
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
```

**关键点说明：**
1. **自动计算时长**：如果提供了开始和结束时间，自动计算时长
2. **时间校验**：确保时间合理
3. **统计方法**：使用 stream API 进行数据统计

---

## 📋 执行步骤

### Step 1：创建 Mapper 接口

1. 在 `livm-common/src/main/java/com/yct/livm/common/mapper/` 目录下创建 3 个 Mapper 文件
2. 复制上面的代码到对应文件
3. 确保包名正确

---

### Step 2：创建 Service 接口

1. 在 `livm-common/src/main/java/com/yct/livm/common/service/` 目录下创建 3 个 Service 接口文件
2. 复制上面的代码到对应文件
3. 确保包名正确

---

### Step 3：创建 Service 实现类

1. 在 `livm-web-front/src/main/java/com/yct/livm/web/front/service/` 目录下创建 3 个 Service 实现类文件
2. 复制上面的代码到对应文件
3. 确保包名正确

---

### Step 4：添加 ResultCode 枚举

需要在 `ResultCode` 枚举中添加健康追踪相关的错误码：

```java
// 在 ResultCode 枚举中添加
HEALTH_SLEEP_NOT_FOUND(6801, "睡眠记录不存在"),
HEALTH_SLEEP_FORBIDDEN(6803, "无权访问该睡眠记录"),
HEALTH_SLEEP_BAD_REQUEST(6800, "睡眠记录参数错误"),

HEALTH_EXERCISE_NOT_FOUND(6901, "运动记录不存在"),
HEALTH_EXERCISE_FORBIDDEN(6903, "无权访问该运动记录"),
HEALTH_EXERCISE_BAD_REQUEST(6900, "运动记录参数错误"),
```

---

### Step 5：编译检查

1. 使用 Maven 编译项目：`mvn clean compile`
2. 检查是否有编译错误
3. 修复所有错误

---

## ✅ 完成检查清单

- [ ] 3 个 Mapper 接口已创建
- [ ] 3 个 Service 接口已创建
- [ ] 3 个 Service 实现类已创建
- [ ] ResultCode 枚举已添加健康追踪相关错误码
- [ ] 所有代码编译通过
- [ ] 包名和文件路径正确

---

## 🔗 下一步

完成本阶段后，继续下一文档：
- `02-健康追踪-开发指南-03-Controller层开发.md`

---

## 💡 常见问题

**Q1：为什么睡眠时长要自动计算？**
A：避免前端计算错误，后端计算更可靠。同时统一计算逻辑，便于维护。

**Q2：为什么运动记录的时长可选？**
A：不同运动的记录方式不同。有些运动可能只记录距离，不记录时长。灵活设计，满足不同需求。

**Q3：为什么运动类型表没有 user_id？**
A：运动类型是系统级的，所有用户共享。如果需要用户自定义类型，可以后续扩展。

**Q4：为什么统计方法使用 stream？**
A：代码简洁，性能好（一次遍历完成），易于理解。

**Q5：为什么需要校验时间？**
A：确保数据合理性，避免错误数据影响统计和分析结果。
