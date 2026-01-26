# 财务管家模块开发指南 - 03：Controller 层开发

> 本文档是财务管家模块的第三部分，主要完成 Controller 层（API 接口）的开发

---

## 📋 本阶段目标

1. 创建 Controller 接口（RESTful API）
2. 实现账户、分类、记录、预算的 CRUD 接口
3. 实现数据统计和报表查询接口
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

### RESTful API 设计原则

1. **资源导向**：URL 表示资源，而不是动作
   - ✅ `/api/front/finance/accounts`（账户资源）
   - ❌ `/api/front/finance/getAccounts`（动作）

2. **HTTP 方法**：使用 HTTP 方法表示操作
   - `GET`：查询
   - `POST`：创建
   - `PUT`：更新
   - `DELETE`：删除

3. **状态码**：使用 HTTP 状态码表示结果
   - `200`：成功
   - `400`：参数错误
   - `401`：未授权
   - `500`：服务器错误

---

## 📁 文件位置说明

所有 Controller 放在：`livm-web-front/src/main/java/com/yct/livm/web/front/controller/`

**为什么放在 web-front？**
- 这是前端模块的接口
- 与 web-admin（管理后台）的接口分离
- 可以有不同的权限控制和业务逻辑

---

## 1️⃣ 账户管理 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/FinanceAccountController.java`

```java
package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.FinanceAccountCreateDTO;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IFinanceAccountService;
import com.yct.livm.common.utils.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 财务账户Controller
 * 
 * @author Gx
 * @date 2026-01-23
 */
@RestController
@RequestMapping("/front/finance/accounts")
public class FinanceAccountController {
    
    @Autowired
    private IFinanceAccountService accountService;
    
    /**
     * 获取账户列表
     * 
     * 为什么使用 GET 方法？
     * - GET 用于查询操作
     * - 符合 RESTful 规范
     * 
     * 为什么不需要参数？
     * - user_id 由后端自动获取
     * - 返回当前用户的所有账户
     */
    @GetMapping
    public Result<List<FinanceAccount>> listAccounts() {
        Long userId = SecurityUtils.requireCurrentUserId();
        List<FinanceAccount> accounts = accountService.listByUserId(userId);
        return Result.success(accounts);
    }
    
    /**
     * 获取账户详情
     * 
     * 为什么使用路径变量？
     * - RESTful 规范：资源ID放在路径中
     * - 语义清晰：/accounts/{id} 表示获取ID为{id}的账户
     */
    @GetMapping("/{id}")
    public Result<FinanceAccount> getAccount(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        // 为什么需要查询并校验？
        // - 确保账户存在
        // - 确保账户属于当前用户（权限校验）
        FinanceAccount account = accountService.getById(id);
        if (account == null || account.getDelFlag() == 1) {
            return Result.error("账户不存在");
        }
        if (!account.getUserId().equals(userId)) {
            return Result.error("无权访问此账户");
        }
        
        return Result.success(account);
    }
    
    /**
     * 创建账户
     * 
     * 为什么使用 POST 方法？
     * - POST 用于创建资源
     * - 符合 RESTful 规范
     * 
     * 为什么使用 @Valid？
     * - 自动校验 DTO 中的验证注解（@NotBlank、@NotNull 等）
     * - 如果校验失败，自动返回 400 错误
     * 
     * 为什么使用 DTO 而不是 Entity？
     * - DTO 不包含 user_id，由后端自动填充（安全考虑）
     * - DTO 只包含前端需要传递的字段
     * - 避免暴露实体类的内部结构
     */
    @PostMapping
    public Result<Long> createAccount(@Valid @RequestBody FinanceAccountDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        // 为什么需要转换 DTO 到 Entity？
        // - DTO 用于接收前端数据
        // - Entity 用于数据库操作
        // - 职责分离，各司其职
        FinanceAccount account = new FinanceAccount();
        BeanUtils.copyProperties(dto, account);
        
        Long accountId = accountService.createAccount(account, userId);
        return Result.success(accountId);
    }
    
    /**
     * 更新账户
     * 
     * 为什么使用 PUT 方法？
     * - PUT 用于更新资源
     * - 符合 RESTful 规范
     * 
     * 为什么路径中包含 id？
     * - 明确指定要更新的资源
     * - 符合 RESTful 规范
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateAccount(
            @PathVariable Long id,
            @Valid @RequestBody FinanceAccountDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        FinanceAccount account = new FinanceAccount();
        BeanUtils.copyProperties(dto, account);
        account.setId(id);  // 设置ID，确保更新正确的记录
        
        boolean success = accountService.updateAccount(account, userId);
        return Result.success(success);
    }
    
    /**
     * 删除账户
     * 
     * 为什么使用 DELETE 方法？
     * - DELETE 用于删除资源
     * - 符合 RESTful 规范
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteAccount(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = accountService.deleteAccount(id, userId);
        return Result.success(success);
    }
}
```

**关键点说明：**
1. **@RestController**：自动将返回值转换为 JSON
2. **@RequestMapping**：定义基础路径
3. **SecurityUtils.requireCurrentUserId()**：获取当前用户ID，确保安全
4. **BeanUtils.copyProperties()**：DTO 转 Entity 的工具方法
5. **Result.success()**：统一返回格式

---

## 2️⃣ 分类管理 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/FinanceCategoryController.java`

```java
package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.FinanceCategoryCreateDTO;
import com.yct.livm.common.model.pojo.FinanceCategory;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IFinanceCategoryService;
import com.yct.livm.common.utils.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 财务分类Controller
 * 
 * @author Gx
 * @date 2026-01-23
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
        
        FinanceCategory category = categoryService.getById(id);
        if (category == null || category.getDelFlag() == 1) {
            return Result.error("分类不存在");
        }
        if (!category.getUserId().equals(userId)) {
            return Result.error("无权访问此分类");
        }
        
        return Result.success(category);
    }
    
    /**
     * 创建分类
     */
    @PostMapping
    public Result<Long> createCategory(@Valid @RequestBody FinanceCategoryDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        FinanceCategory category = new FinanceCategory();
        BeanUtils.copyProperties(dto, category);
        
        Long categoryId = categoryService.createCategory(category, userId);
        return Result.success(categoryId);
    }
    
    /**
     * 更新分类
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateCategory(
            @PathVariable Long id,
            @Valid @RequestBody FinanceCategoryDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        FinanceCategory category = new FinanceCategory();
        BeanUtils.copyProperties(dto, category);
        category.setId(id);
        
        boolean success = categoryService.updateCategory(category, userId);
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
```

---

## 3️⃣ 记录管理 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/FinanceRecordController.java`

```java
package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.dto.FinanceRecordCreateDTO;
import com.yct.livm.common.model.pojo.FinanceRecord;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IFinanceRecordService;
import com.yct.livm.common.utils.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Map;

/**
 * 财务记录Controller
 * 
 * @author Gx
 * @date 2026-01-23
 */
@RestController
@RequestMapping("/front/finance/records")
public class FinanceRecordController {
    
    @Autowired
    private IFinanceRecordService recordService;
    
    /**
     * 分页查询记录
     * 
     * 为什么使用 POST 而不是 GET？
     * - 查询条件较多，使用 POST 可以在请求体中传递复杂对象
     * - 避免 URL 过长
     * - 更灵活的参数传递
     * 
     * 也可以使用 GET + 查询参数，但参数多时 URL 会很长
     */
    @PostMapping("/page")
    public Result<IPage<FinanceRecord>> pageRecords(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) Long accountId,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(required = false) Integer recordType,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        Page<FinanceRecord> page = new Page<>(pageNum, pageSize);
        IPage<FinanceRecord> result = recordService.pageRecords(
                page, userId, accountId, categoryId, recordType, startDate, endDate
        );
        
        return Result.success(result);
    }
    
    /**
     * 获取记录详情
     */
    @GetMapping("/{id}")
    public Result<FinanceRecord> getRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        FinanceRecord record = recordService.getById(id);
        if (record == null || record.getDelFlag() == 1) {
            return Result.error("记录不存在");
        }
        if (!record.getUserId().equals(userId)) {
            return Result.error("无权访问此记录");
        }
        
        return Result.success(record);
    }
    
    /**
     * 创建记录
     */
    @PostMapping
    public Result<Long> createRecord(@Valid @RequestBody FinanceRecordDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        FinanceRecord record = new FinanceRecord();
        BeanUtils.copyProperties(dto, record);
        
        Long recordId = recordService.createRecord(record, userId);
        return Result.success(recordId);
    }
    
    /**
     * 更新记录
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateRecord(
            @PathVariable Long id,
            @Valid @RequestBody FinanceRecordDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        FinanceRecord record = new FinanceRecord();
        BeanUtils.copyProperties(dto, record);
        record.setId(id);
        
        boolean success = recordService.updateRecord(record, userId);
        return Result.success(success);
    }
    
    /**
     * 删除记录
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = recordService.deleteRecord(id, userId);
        return Result.success(success);
    }
    
    /**
     * 统计总金额
     * 
     * 为什么单独提供一个统计接口？
     * - 统计是常用操作，单独接口更清晰
     * - 可以缓存统计结果，提高性能
     */
    @GetMapping("/sum")
    public Result<BigDecimal> sumAmount(
            @RequestParam Integer recordType,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        BigDecimal sum = recordService.sumAmount(userId, recordType, startDate, endDate);
        return Result.success(sum);
    }
    
    /**
     * 按分类统计金额
     * 
     * 为什么返回 Map？
     * - Map<分类ID, 金额> 便于前端展示
     * - 前端可以根据分类ID查询分类名称
     */
    @GetMapping("/sum-by-category")
    public Result<Map<Long, BigDecimal>> sumAmountByCategory(
            @RequestParam Integer recordType,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<Long, BigDecimal> result = recordService.sumAmountByCategory(
                userId, recordType, startDate, endDate
        );
        return Result.success(result);
    }
}
```

**关键点说明：**
1. **@DateTimeFormat**：自动将字符串转换为 LocalDate
2. **@RequestParam(required = false)**：参数可选
3. **分页查询**：使用 MyBatis Plus 的 Page 对象

---

## 4️⃣ 预算管理 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/FinanceBudgetController.java`

```java
package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.FinanceBudgetCreateDTO;
import com.yct.livm.common.model.pojo.FinanceBudget;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IFinanceBudgetService;
import com.yct.livm.common.utils.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 财务预算Controller
 * 
 * @author Gx
 * @date 2026-01-23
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
        
        FinanceBudget budget = budgetService.getById(id);
        if (budget == null || budget.getDelFlag() == 1) {
            return Result.error("预算不存在");
        }
        if (!budget.getUserId().equals(userId)) {
            return Result.error("无权访问此预算");
        }
        
        return Result.success(budget);
    }
    
    /**
     * 创建预算
     */
    @PostMapping
    public Result<Long> createBudget(@Valid @RequestBody FinanceBudgetDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        FinanceBudget budget = new FinanceBudget();
        BeanUtils.copyProperties(dto, budget);
        
        Long budgetId = budgetService.createBudget(budget, userId);
        return Result.success(budgetId);
    }
    
    /**
     * 更新预算
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateBudget(
            @PathVariable Long id,
            @Valid @RequestBody FinanceBudgetDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        FinanceBudget budget = new FinanceBudget();
        BeanUtils.copyProperties(dto, budget);
        budget.setId(id);
        
        boolean success = budgetService.updateBudget(budget, userId);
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
```

---

## 5️⃣ 报表统计 Controller

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/controller/FinanceReportController.java`

```java
package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.service.IFinanceRecordService;
import com.yct.livm.common.utils.SecurityUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;

/**
 * 财务报表Controller
 * 
 * 为什么单独创建一个 Controller？
 * - 报表功能较多，单独 Controller 更清晰
 * - 便于后续扩展报表功能
 * 
 * @author Gx
 * @date 2026-01-23
 */
@RestController
@RequestMapping("/front/finance/reports")
public class FinanceReportController {
    
    @Autowired
    private IFinanceRecordService recordService;
    
    /**
     * 获取仪表盘汇总数据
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
        
        // 统计收入总额
        BigDecimal incomeTotal = recordService.sumAmount(userId, 1, startDate, endDate);
        if (incomeTotal == null) {
            incomeTotal = BigDecimal.ZERO;
        }
        
        // 统计支出总额
        BigDecimal expenseTotal = recordService.sumAmount(userId, 2, startDate, endDate);
        if (expenseTotal == null) {
            expenseTotal = BigDecimal.ZERO;
        }
        
        // 计算结余
        BigDecimal balance = incomeTotal.subtract(expenseTotal);
        
        // 按分类统计收入
        Map<Long, BigDecimal> incomeByCategory = recordService.sumAmountByCategory(
                userId, 1, startDate, endDate
        );
        
        // 按分类统计支出
        Map<Long, BigDecimal> expenseByCategory = recordService.sumAmountByCategory(
                userId, 2, startDate, endDate
        );
        
        // 组装返回数据
        Map<String, Object> result = new HashMap<>();
        result.put("incomeTotal", incomeTotal);
        result.put("expenseTotal", expenseTotal);
        result.put("balance", balance);
        result.put("incomeByCategory", incomeByCategory);
        result.put("expenseByCategory", expenseByCategory);
        result.put("startDate", startDate);
        result.put("endDate", endDate);
        
        return Result.success(result);
    }
    
    /**
     * 获取月度收支趋势
     * 
     * 为什么返回 Map？
     * - Map<月份, 金额> 便于前端绘制折线图
     * - 前端可以使用 ECharts 等图表库展示
     */
    @GetMapping("/monthly-trend")
    public Result<Map<String, BigDecimal>> getMonthlyTrend(
            @RequestParam Integer recordType,
            @RequestParam Integer year
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        
        Map<String, BigDecimal> trend = new HashMap<>();
        
        // 遍历12个月，统计每月的金额
        for (int month = 1; month <= 12; month++) {
            LocalDate startDate = LocalDate.of(year, month, 1);
            LocalDate endDate = startDate.withDayOfMonth(startDate.lengthOfMonth());  // 本月最后一天
            
            BigDecimal amount = recordService.sumAmount(userId, recordType, startDate, endDate);
            if (amount == null) {
                amount = BigDecimal.ZERO;
            }
            
            trend.put(String.format("%02d", month), amount);  // "01", "02", ..., "12"
        }
        
        return Result.success(trend);
    }
}
```

**关键点说明：**
1. **汇总接口**：一次请求获取多个统计数据，减少请求次数
2. **趋势统计**：按月份统计，便于绘制折线图
3. **默认日期**：如果没有指定日期，使用本月数据

---

## 📋 执行步骤

### Step 1：创建 Controller 文件

1. 在 `livm-web-front/src/main/java/com/yct/livm/web/front/controller/` 目录下创建 5 个 Controller 文件
2. 复制上面的代码到对应文件
3. 确保包名正确

---

### Step 2：检查依赖

确保以下类存在：
- `Result`：统一返回格式（应该在 common 模块中）
- `SecurityUtils`：安全工具类（应该在 common 模块中）
- `BusinessException`：业务异常类（应该在 common 模块中）

如果不存在，需要先创建这些基础类。

---

### Step 3：编译检查

1. 使用 Maven 编译项目：`mvn clean compile`
2. 检查是否有编译错误
3. 修复所有错误

---

### Step 4：测试接口（可选）

可以使用 Postman 或浏览器测试接口：
- 启动后端服务
- 测试各个接口是否正常

---

## ✅ 完成检查清单

- [ ] 5 个 Controller 已创建
- [ ] 所有代码编译通过
- [ ] 包名和文件路径正确
- [ ] 所有接口都使用了 `SecurityUtils.requireCurrentUserId()`
- [ ] 所有创建/更新接口都使用了 `@Valid` 注解

---

## 🔗 下一步

完成本阶段后，继续下一文档：
- `01-财务管家-开发指南-04-前端开发-01-API封装与基础页面.md`

---

## 💡 常见问题

**Q1：为什么分页查询使用 POST 而不是 GET？**
A：查询条件较多时，使用 POST 可以在请求体中传递复杂对象，避免 URL 过长。也可以使用 GET + 查询参数，但参数多时 URL 会很长。

**Q2：为什么每个接口都要调用 SecurityUtils.requireCurrentUserId()？**
A：安全考虑。确保每个接口都能获取到当前用户ID，用于数据隔离和权限校验。这是"零信任原则"的体现。

**Q3：为什么使用 DTO 而不是直接使用 Entity？**
A：
- 安全：DTO 不包含 user_id，由后端自动填充
- 灵活性：不同接口可能需要不同的字段组合
- 解耦：前端不需要知道实体类的内部结构

**Q4：为什么统计接口单独放在 ReportController？**
A：报表功能较多，单独 Controller 更清晰，便于后续扩展报表功能。
