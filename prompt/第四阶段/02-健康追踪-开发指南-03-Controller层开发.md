# 健康追踪模块开发指南 - 03：Controller 层开发

> 本文档是健康追踪模块的第三部分，主要完成 Controller 层（API 接口）的开发

---

## 📋 本阶段目标

1. 创建 Controller 接口（RESTful API）
2. 实现睡眠记录和运动记录的 CRUD 接口
3. 实现数据统计和分析接口
4. 理解 RESTful API 设计原则
5. 理解为什么这样设计

---

## 🏗️ Controller 层的作用

### 为什么需要 Controller 层？

1. **接口定义**：定义对外提供的 API 接口
2. **参数接收**：接收前端传递的参数
3. **参数校验**：使用 `@Valid` 注解进行参数校验
4. **调用 Service**：调用 Service 层处理业务逻辑
5. **返回结果**：统一返回 `Result<T>` 格式

---

## 📁 文件位置说明

所有 Controller 放在：`livm-web-front/src/main/java/com/yct/livm/web/front/controller/`

---

## 1️⃣ 睡眠记录管理 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/HealthSleepController.java`

```java
package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.dto.HealthSleepCreateDTO;
import com.yct.livm.common.model.dto.HealthSleepUpdateDTO;
import com.yct.livm.common.model.pojo.HealthSleep;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IHealthSleepService;
import com.yct.livm.common.utils.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.Map;

/**
 * 睡眠记录Controller
 * 
 * @author Gx
 * @date 2026-01-27
 */
@RestController
@RequestMapping("/front/health/sleep")
public class HealthSleepController {
    
    @Autowired
    private IHealthSleepService sleepService;
    
    /**
     * 分页查询睡眠记录
     */
    @PostMapping("/page")
    public Result<IPage<HealthSleep>> pageSleepRecords(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        Page<HealthSleep> page = new Page<>(pageNum, pageSize);
        IPage<HealthSleep> result = sleepService.pageSleepRecords(
                page, userId, startDate, endDate
        );
        
        return Result.success(result);
    }
    
    /**
     * 获取睡眠记录详情
     */
    @GetMapping("/{id}")
    public Result<HealthSleep> getSleepRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        HealthSleep sleep = sleepService.getSleepRecordById(id, userId);
        return Result.success(sleep);
    }
    
    /**
     * 创建睡眠记录
     */
    @PostMapping
    public Result<Long> createSleepRecord(@Valid @RequestBody HealthSleepCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        HealthSleep sleep = new HealthSleep();
        BeanUtils.copyProperties(dto, sleep);
        
        Long sleepId = sleepService.createSleepRecord(sleep, userId);
        return Result.success(sleepId);
    }
    
    /**
     * 更新睡眠记录
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateSleepRecord(
            @PathVariable Long id,
            @Valid @RequestBody HealthSleepUpdateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        HealthSleep sleep = new HealthSleep();
        BeanUtils.copyProperties(dto, sleep);
        sleep.setId(id);
        
        boolean success = sleepService.updateSleepRecord(sleep, userId);
        return Result.success(success);
    }
    
    /**
     * 删除睡眠记录
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteSleepRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = sleepService.deleteSleepRecord(id, userId);
        return Result.success(success);
    }
    
    /**
     * 获取平均睡眠时长
     */
    @GetMapping("/average-duration")
    public Result<Double> getAverageSleepDuration(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Double average = sleepService.getAverageSleepDuration(userId, startDate, endDate);
        return Result.success(average);
    }
    
    /**
     * 获取睡眠记录数量
     */
    @GetMapping("/count")
    public Result<Long> countSleepRecords(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Long count = sleepService.countSleepRecords(userId, startDate, endDate);
        return Result.success(count);
    }
    
    /**
     * 按日期获取睡眠时长（用于图表展示）
     */
    @GetMapping("/duration-by-date")
    public Result<Map<String, Integer>> getSleepDurationByDate(
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<String, Integer> result = sleepService.getSleepDurationByDate(userId, startDate, endDate);
        return Result.success(result);
    }
}
```

---

## 2️⃣ 运动类型管理 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/HealthExerciseTypeController.java`

```java
package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.pojo.HealthExerciseType;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IHealthExerciseTypeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 运动类型Controller
 * 
 * @author Gx
 * @date 2026-01-27
 */
@RestController
@RequestMapping("/front/health/exercise-types")
public class HealthExerciseTypeController {
    
    @Autowired
    private IHealthExerciseTypeService exerciseTypeService;
    
    /**
     * 获取所有运动类型列表
     * 
     * 为什么不需要 user_id？
     * - 运动类型是系统级的，所有用户共享
     * - 不需要权限校验
     */
    @GetMapping
    public Result<List<HealthExerciseType>> listExerciseTypes() {
        List<HealthExerciseType> types = exerciseTypeService.listAllTypes();
        return Result.success(types);
    }
}
```

---

## 3️⃣ 运动记录管理 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/HealthExerciseController.java`

```java
package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.dto.HealthExerciseCreateDTO;
import com.yct.livm.common.model.dto.HealthExerciseUpdateDTO;
import com.yct.livm.common.model.pojo.HealthExercise;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IHealthExerciseService;
import com.yct.livm.common.utils.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.Map;

/**
 * 运动记录Controller
 * 
 * @author Gx
 * @date 2026-01-27
 */
@RestController
@RequestMapping("/front/health/exercises")
public class HealthExerciseController {
    
    @Autowired
    private IHealthExerciseService exerciseService;
    
    /**
     * 分页查询运动记录
     */
    @PostMapping("/page")
    public Result<IPage<HealthExercise>> pageExerciseRecords(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) Long exerciseTypeId,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        Page<HealthExercise> page = new Page<>(pageNum, pageSize);
        IPage<HealthExercise> result = exerciseService.pageExerciseRecords(
                page, userId, exerciseTypeId, startDate, endDate
        );
        
        return Result.success(result);
    }
    
    /**
     * 获取运动记录详情
     */
    @GetMapping("/{id}")
    public Result<HealthExercise> getExerciseRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        HealthExercise exercise = exerciseService.getExerciseRecordById(id, userId);
        return Result.success(exercise);
    }
    
    /**
     * 创建运动记录
     */
    @PostMapping
    public Result<Long> createExerciseRecord(@Valid @RequestBody HealthExerciseCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        HealthExercise exercise = new HealthExercise();
        BeanUtils.copyProperties(dto, exercise);
        
        Long exerciseId = exerciseService.createExerciseRecord(exercise, userId);
        return Result.success(exerciseId);
    }
    
    /**
     * 更新运动记录
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateExerciseRecord(
            @PathVariable Long id,
            @Valid @RequestBody HealthExerciseUpdateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        HealthExercise exercise = new HealthExercise();
        BeanUtils.copyProperties(dto, exercise);
        exercise.setId(id);
        
        boolean success = exerciseService.updateExerciseRecord(exercise, userId);
        return Result.success(success);
    }
    
    /**
     * 删除运动记录
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteExerciseRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = exerciseService.deleteExerciseRecord(id, userId);
        return Result.success(success);
    }
    
    /**
     * 获取总运动时长
     */
    @GetMapping("/total-duration")
    public Result<Integer> getTotalExerciseDuration(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Integer total = exerciseService.getTotalExerciseDuration(userId, startDate, endDate);
        return Result.success(total);
    }
    
    /**
     * 获取总消耗卡路里
     */
    @GetMapping("/total-calories")
    public Result<Integer> getTotalCalories(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Integer total = exerciseService.getTotalCalories(userId, startDate, endDate);
        return Result.success(total);
    }
    
    /**
     * 按运动类型统计运动次数
     */
    @GetMapping("/count-by-type")
    public Result<Map<Long, Long>> getExerciseCountByType(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<Long, Long> result = exerciseService.getExerciseCountByType(userId, startDate, endDate);
        return Result.success(result);
    }
    
    /**
     * 按日期获取运动时长（用于图表展示）
     */
    @GetMapping("/duration-by-date")
    public Result<Map<String, Integer>> getExerciseDurationByDate(
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<String, Integer> result = exerciseService.getExerciseDurationByDate(userId, startDate, endDate);
        return Result.success(result);
    }
}
```

---

## 4️⃣ 健康报告 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/HealthReportController.java`

```java
package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IHealthExerciseService;
import com.yct.livm.common.service.IHealthSleepService;
import com.yct.livm.common.utils.SecurityUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;

/**
 * 健康报告Controller
 * 
 * 为什么单独创建一个 Controller？
 * - 健康报告功能较多，单独 Controller 更清晰
 * - 便于后续扩展报告功能
 * 
 * @author Gx
 * @date 2026-01-27
 */
@RestController
@RequestMapping("/front/health/reports")
public class HealthReportController {
    
    @Autowired
    private IHealthSleepService sleepService;
    
    @Autowired
    private IHealthExerciseService exerciseService;
    
    /**
     * 获取健康报告汇总数据
     * 
     * 为什么提供汇总接口？
     * - 前端仪表盘需要多个统计数据
     * - 一次请求获取所有数据，减少请求次数
     * - 提高前端加载速度
     */
    @GetMapping("/summary")
    public Result<Map<String, Object>> getSummary(
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        // 如果没有指定日期，默认使用本月
        if (startDate == null) {
            startDate = LocalDate.now().withDayOfMonth(1);  // 本月第一天
        }
        if (endDate == null) {
            endDate = LocalDate.now();  // 今天
        }
        
        // 睡眠统计
        Double averageSleepDuration = sleepService.getAverageSleepDuration(userId, startDate, endDate);
        Long sleepRecordCount = sleepService.countSleepRecords(userId, startDate, endDate);
        
        // 运动统计
        Integer totalExerciseDuration = exerciseService.getTotalExerciseDuration(userId, startDate, endDate);
        Integer totalCalories = exerciseService.getTotalCalories(userId, startDate, endDate);
        Map<Long, Long> exerciseCountByType = exerciseService.getExerciseCountByType(userId, startDate, endDate);
        
        // 组装返回数据
        Map<String, Object> result = new HashMap<>();
        result.put("averageSleepDuration", averageSleepDuration);
        result.put("sleepRecordCount", sleepRecordCount);
        result.put("totalExerciseDuration", totalExerciseDuration);
        result.put("totalCalories", totalCalories);
        result.put("exerciseCountByType", exerciseCountByType);
        result.put("startDate", startDate);
        result.put("endDate", endDate);
        
        return Result.success(result);
    }
}
```

---

## 📋 执行步骤

### Step 1：创建 Controller 文件

1. 在 `livm-web-front/src/main/java/com/yct/livm/web/front/controller/` 目录下创建 4 个 Controller 文件
2. 复制上面的代码到对应文件
3. 确保包名正确

---

### Step 2：检查依赖

确保以下类存在：
- `Result`：统一返回格式
- `SecurityUtils`：安全工具类
- `BusinessException`：业务异常类
- `ResultCode`：错误码枚举（需要添加健康追踪相关错误码）

---

### Step 3：编译检查

1. 使用 Maven 编译项目：`mvn clean compile`
2. 检查是否有编译错误
3. 修复所有错误

---

### Step 4：测试接口（可选）

可以使用 Postman 或 Apifox 测试接口：
- 启动后端服务
- 测试各个接口是否正常

---

## ✅ 完成检查清单

- [ ] 4 个 Controller 已创建
- [ ] 所有代码编译通过
- [ ] 包名和文件路径正确
- [ ] 所有接口都使用了 `SecurityUtils.requireCurrentUserId()`
- [ ] 所有创建/更新接口都使用了 `@Valid` 注解
- [ ] ResultCode 枚举已添加健康追踪相关错误码

---

## 🔗 下一步

完成本阶段后，继续下一文档：
- `02-健康追踪-开发指南-04-前端开发-01-API封装与路由配置.md`

---

## 💡 常见问题

**Q1：为什么运动类型接口不需要 user_id？**
A：运动类型是系统级的，所有用户共享，不需要权限校验。

**Q2：为什么健康报告单独一个 Controller？**
A：健康报告功能较多，单独 Controller 更清晰，便于后续扩展报告功能。

**Q3：为什么汇总接口要提供默认日期？**
A：提高用户体验，如果没有指定日期，默认使用本月数据，符合用户的使用习惯。

**Q4：为什么统计接口单独提供？**
A：统计是常用操作，单独接口更清晰，可以缓存统计结果，提高性能。
