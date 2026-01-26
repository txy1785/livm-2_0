# 财务管家模块开发指南 - 02：Mapper 与 Service 层开发

> 本文档是财务管家模块的第二部分，主要完成 Mapper 接口和 Service 业务逻辑层的开发

---

## 📋 本阶段目标

1. 创建 Mapper 接口（数据访问层）
2. 创建 Service 接口和实现类（业务逻辑层）
3. 实现账户、分类、记录、预算的 CRUD 操作
4. 实现数据统计和报表查询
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

4. **复用性**：
   - 同一个 Mapper 可以被多个 Service 使用
   - 同一个 Service 可以被多个 Controller 使用

---

## 📁 文件位置说明

### Mapper 接口
- 位置：`livm-common/src/main/java/com/yct/livm/common/mapper/`
- 命名：`FinanceAccountMapper.java`、`FinanceCategoryMapper.java` 等

### Service 接口
- 位置：`livm-common/src/main/java/com/yct/livm/common/service/`
- 命名：`IFinanceAccountService.java`、`IFinanceCategoryService.java` 等

### Service 实现类
- 位置：`livm-web-front/src/main/java/com/yct/livm/web/front/service/`
- 命名：`FinanceAccountServiceImpl.java`、`FinanceCategoryServiceImpl.java` 等

**为什么 Service 实现类放在 web-front？**
- 不同模块（web-front、web-admin）可能有不同的业务逻辑
- 接口定义在 common，实现放在具体模块

---

## 1️⃣ 账户管理（FinanceAccount）

### 1.1 Mapper 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/mapper/FinanceAccountMapper.java`

```java
package com.yct.livm.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.FinanceAccount;
import org.apache.ibatis.annotations.Mapper;

/**
 * 财务账户Mapper
 * 
 * @author Gx
 * @date 2026-01-23
 */
@Mapper
public interface FinanceAccountMapper extends BaseMapper<FinanceAccount> {
    // MyBatis Plus 的 BaseMapper 已经提供了基础的 CRUD 方法
    // 如果需要自定义 SQL，可以在这里添加方法
}
```

**为什么继承 BaseMapper？**
- MyBatis Plus 提供了基础的 CRUD 方法（insert、selectById、updateById、deleteById 等）
- 不需要写 SQL，提高开发效率
- 如果需要复杂查询，可以自定义方法

---

### 1.2 Service 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/service/IFinanceAccountService.java`

```java
package com.yct.livm.common.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.FinanceAccount;

import java.util.List;

/**
 * 财务账户Service接口
 * 
 * @author Gx
 * @date 2026-01-23
 */
public interface IFinanceAccountService extends IService<FinanceAccount> {
    
    /**
     * 获取用户的所有账户列表
     * 
     * @param userId 用户ID
     * @return 账户列表
     */
    List<FinanceAccount> listByUserId(Long userId);
    
    /**
     * 创建账户
     * 
     * @param account 账户信息（不包含 user_id）
     * @param userId 用户ID（由后端获取）
     * @return 账户ID
     */
    Long createAccount(FinanceAccount account, Long userId);
    
    /**
     * 更新账户
     * 
     * @param account 账户信息
     * @param userId 用户ID（用于权限校验）
     * @return 是否成功
     */
    boolean updateAccount(FinanceAccount account, Long userId);
    
    /**
     * 删除账户（逻辑删除）
     * 
     * @param accountId 账户ID
     * @param userId 用户ID（用于权限校验）
     * @return 是否成功
     */
    boolean deleteAccount(Long accountId, Long userId);
}
```

**为什么方法参数包含 userId？**
- 安全考虑：确保用户只能操作自己的数据
- 在 Service 层进行权限校验，而不是依赖前端

---

### 1.3 Service 实现类

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/service/FinanceAccountServiceImpl.java`

```java
package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.mapper.FinanceAccountMapper;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.common.service.IFinanceAccountService;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;

/**
 * 财务账户Service实现类
 * 
 * @author Gx
 * @date 2026-01-23
 */
@Service
public class FinanceAccountServiceImpl 
        extends ServiceImpl<FinanceAccountMapper, FinanceAccount> 
        implements IFinanceAccountService {
    
    @Override
    public List<FinanceAccount> listByUserId(Long userId) {
        // 为什么使用 LambdaQueryWrapper？
        // - 类型安全：编译时检查字段名
        // - 代码提示：IDE 可以自动补全
        // - 可读性好：代码更清晰
        LambdaQueryWrapper<FinanceAccount> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceAccount::getUserId, userId)
               .eq(FinanceAccount::getDelFlag, 0)  // 只查询未删除的
               .orderByAsc(FinanceAccount::getSort)  // 按排序字段排序
               .orderByDesc(FinanceAccount::getCreateTime);  // 再按创建时间倒序
        return this.list(wrapper);
    }
    
    @Override
    public Long createAccount(FinanceAccount account, Long userId) {
        // 为什么在这里设置 user_id？
        // - 安全考虑：不允许前端传递 user_id
        // - 统一管理：所有数据都通过后端获取 user_id
        account.setUserId(userId);
        
        // 为什么设置默认值？
        // - balance 默认为 0
        if (account.getBalance() == null) {
            account.setBalance(BigDecimal.ZERO);
        }
        
        // sort 默认为 0
        if (account.getSort() == null) {
            account.setSort(0);
        }
        
        // 保存到数据库
        this.save(account);
        
        return account.getId();
    }
    
    @Override
    public boolean updateAccount(FinanceAccount account, Long userId) {
        // 为什么先查询再更新？
        // - 权限校验：确保账户属于当前用户
        // - 数据校验：确保账户存在且未删除
        FinanceAccount existing = this.getById(account.getId());
        if (existing == null || existing.getDelFlag() == 1) {
            throw new BusinessException("账户不存在");
        }
        
        // 权限校验：确保用户只能修改自己的账户
        if (!existing.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此账户");
        }
        
        // 为什么只更新部分字段？
        // - 不允许修改 user_id（安全考虑）
        // - 不允许修改 create_time（数据完整性）
        account.setUserId(userId);  // 确保 user_id 正确
        
        return this.updateById(account);
    }
    
    @Override
    public boolean deleteAccount(Long accountId, Long userId) {
        // 为什么使用逻辑删除？
        // - 保留历史数据
        // - 财务数据很重要，不能轻易删除
        // - 可以用于数据分析和审计
        
        // 权限校验
        FinanceAccount account = this.getById(accountId);
        if (account == null || account.getDelFlag() == 1) {
            throw new BusinessException("账户不存在");
        }
        
        if (!account.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此账户");
        }
        
        // 逻辑删除（MyBatis Plus 的 @TableLogic 会自动处理）
        return this.removeById(accountId);
    }
}
```

**关键点说明：**
1. **继承 ServiceImpl**：MyBatis Plus 提供了基础实现，可以直接使用
2. **LambdaQueryWrapper**：类型安全的查询构造器
3. **权限校验**：每个操作都要校验 user_id
4. **逻辑删除**：使用 `@TableLogic` 注解，MyBatis Plus 自动处理

---

## 2️⃣ 分类管理（FinanceCategory）

### 2.1 Mapper 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/mapper/FinanceCategoryMapper.java`

```java
package com.yct.livm.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.FinanceCategory;
import org.apache.ibatis.annotations.Mapper;

/**
 * 财务分类Mapper
 * 
 * @author Gx
 * @date 2026-01-23
 */
@Mapper
public interface FinanceCategoryMapper extends BaseMapper<FinanceCategory> {
}
```

---

### 2.2 Service 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/service/IFinanceCategoryService.java`

```java
package com.yct.livm.common.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.FinanceCategory;

import java.util.List;

/**
 * 财务分类Service接口
 * 
 * @author Gx
 * @date 2026-01-23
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
     * 
     * @param userId 用户ID
     * @param categoryType 分类类型：1-收入，2-支出
     * @return 分类列表
     */
    List<FinanceCategory> listByUserIdAndType(Long userId, Integer categoryType);
    
    /**
     * 创建分类
     * 
     * @param category 分类信息
     * @param userId 用户ID
     * @return 分类ID
     */
    Long createCategory(FinanceCategory category, Long userId);
    
    /**
     * 更新分类
     * 
     * @param category 分类信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean updateCategory(FinanceCategory category, Long userId);
    
    /**
     * 删除分类（逻辑删除）
     * 
     * @param categoryId 分类ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean deleteCategory(Long categoryId, Long userId);
}
```

---

### 2.3 Service 实现类

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/service/FinanceCategoryServiceImpl.java`

```java
package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.mapper.FinanceCategoryMapper;
import com.yct.livm.common.model.pojo.FinanceCategory;
import com.yct.livm.common.service.IFinanceCategoryService;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 财务分类Service实现类
 * 
 * @author Gx
 * @date 2026-01-23
 */
@Service
public class FinanceCategoryServiceImpl 
        extends ServiceImpl<FinanceCategoryMapper, FinanceCategory> 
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
        // 为什么单独写一个方法？
        // - 前端经常需要按类型查询（收入分类、支出分类）
        // - 避免前端过滤，提高性能
        LambdaQueryWrapper<FinanceCategory> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceCategory::getUserId, userId)
               .eq(FinanceCategory::getCategoryType, categoryType)
               .eq(FinanceCategory::getDelFlag, 0)
               .orderByAsc(FinanceCategory::getSort)
               .orderByDesc(FinanceCategory::getCreateTime);
        return this.list(wrapper);
    }
    
    @Override
    public Long createCategory(FinanceCategory category, Long userId) {
        category.setUserId(userId);
        
        if (category.getSort() == null) {
            category.setSort(0);
        }
        
        this.save(category);
        return category.getId();
    }
    
    @Override
    public boolean updateCategory(FinanceCategory category, Long userId) {
        FinanceCategory existing = this.getById(category.getId());
        if (existing == null || existing.getDelFlag() == 1) {
            throw new BusinessException("分类不存在");
        }
        
        if (!existing.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此分类");
        }
        
        category.setUserId(userId);
        return this.updateById(category);
    }
    
    @Override
    public boolean deleteCategory(Long categoryId, Long userId) {
        FinanceCategory category = this.getById(categoryId);
        if (category == null || category.getDelFlag() == 1) {
            throw new BusinessException("分类不存在");
        }
        
        if (!category.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此分类");
        }
        
        // TODO: 可以检查是否有记录使用此分类
        // 如果有，可以提示用户或阻止删除
        
        return this.removeById(categoryId);
    }
}
```

---

## 3️⃣ 记录管理（FinanceRecord）

### 3.1 Mapper 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/mapper/FinanceRecordMapper.java`

```java
package com.yct.livm.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.FinanceRecord;
import org.apache.ibatis.annotations.Mapper;

/**
 * 财务记录Mapper
 * 
 * @author Gx
 * @date 2026-01-23
 */
@Mapper
public interface FinanceRecordMapper extends BaseMapper<FinanceRecord> {
}
```

---

### 3.2 Service 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/service/IFinanceRecordService.java`

```java
package com.yct.livm.common.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.FinanceRecord;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * 财务记录Service接口
 * 
 * @author Gx
 * @date 2026-01-23
 */
public interface IFinanceRecordService extends IService<FinanceRecord> {
    
    /**
     * 分页查询记录
     * 
     * @param page 分页对象
     * @param userId 用户ID
     * @param accountId 账户ID（可选）
     * @param categoryId 分类ID（可选）
     * @param recordType 记录类型（可选）
     * @param startDate 开始日期（可选，用于筛选 record_date >= startDate）
     * @param endDate 结束日期（可选，用于筛选 record_date <= endDate）
     * @return 分页结果
     * 
     * 注意：startDate 和 endDate 是查询参数，不是数据库字段
     * - 它们用于筛选 finance_record 表中的 record_date 字段
     * - 数据库表中只有 record_date 字段，没有 startDate 和 endDate 字段
     */
    IPage<FinanceRecord> pageRecords(
            Page<FinanceRecord> page,
            Long userId,
            Long accountId,
            Long categoryId,
            Integer recordType,
            LocalDate startDate,
            LocalDate endDate
    );
    
    /**
     * 创建记录
     * 
     * @param record 记录信息
     * @param userId 用户ID
     * @return 记录ID
     */
    Long createRecord(FinanceRecord record, Long userId);
    
    /**
     * 更新记录
     * 
     * @param record 记录信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean updateRecord(FinanceRecord record, Long userId);
    
    /**
     * 删除记录（逻辑删除）
     * 
     * @param recordId 记录ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean deleteRecord(Long recordId, Long userId);
    
    /**
     * 统计指定日期范围内的总金额
     * 
     * @param userId 用户ID
     * @param recordType 记录类型：1-收入，2-支出
     * @param startDate 开始日期（可选，用于筛选 record_date >= startDate）
     * @param endDate 结束日期（可选，用于筛选 record_date <= endDate）
     * @return 总金额
     * 
     * 注意：startDate 和 endDate 是查询参数，不是数据库字段
     * - 它们用于筛选 finance_record 表中的 record_date 字段
     */
    BigDecimal sumAmount(Long userId, Integer recordType, LocalDate startDate, LocalDate endDate);
    
    /**
     * 按分类统计金额
     * 
     * @param userId 用户ID
     * @param recordType 记录类型
     * @param startDate 开始日期（可选，用于筛选 record_date >= startDate）
     * @param endDate 结束日期（可选，用于筛选 record_date <= endDate）
     * @return Map<分类ID, 金额>
     * 
     * 注意：startDate 和 endDate 是查询参数，不是数据库字段
     * - 它们用于筛选 finance_record 表中的 record_date 字段
     */
    Map<Long, BigDecimal> sumAmountByCategory(
            Long userId, 
            Integer recordType, 
            LocalDate startDate, 
            LocalDate endDate
    );
}
```

---

### 3.3 Service 实现类

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/service/FinanceRecordServiceImpl.java`

```java
package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.mapper.FinanceRecordMapper;
import com.yct.livm.common.model.pojo.FinanceRecord;
import com.yct.livm.common.service.IFinanceRecordService;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 财务记录Service实现类
 * 
 * @author Gx
 * @date 2026-01-23
 */
@Service
public class FinanceRecordServiceImpl 
        extends ServiceImpl<FinanceRecordMapper, FinanceRecord> 
        implements IFinanceRecordService {
    
    @Override
    public IPage<FinanceRecord> pageRecords(
            Page<FinanceRecord> page,
            Long userId,
            Long accountId,
            Long categoryId,
            Integer recordType,
            LocalDate startDate,
            LocalDate endDate
    ) {
        // 为什么使用 LambdaQueryWrapper？
        // - 动态构建查询条件
        // - 只添加非空的条件，避免查询错误
        LambdaQueryWrapper<FinanceRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceRecord::getUserId, userId)
               .eq(FinanceRecord::getDelFlag, 0);
        
        // 动态添加条件
        if (accountId != null) {
            wrapper.eq(FinanceRecord::getAccountId, accountId);
        }
        if (categoryId != null) {
            wrapper.eq(FinanceRecord::getCategoryId, categoryId);
        }
        if (recordType != null) {
            wrapper.eq(FinanceRecord::getRecordType, recordType);
        }
        // 为什么 startDate 和 endDate 是查询参数而不是数据库字段？
        // - 它们是用于筛选 record_date 字段的查询条件
        // - 数据库表中只有 record_date 字段，没有 startDate 和 endDate 字段
        // - 这样可以灵活地查询任意日期范围的记录
        if (startDate != null) {
            wrapper.ge(FinanceRecord::getRecordDate, startDate);  // record_date >= startDate
        }
        if (endDate != null) {
            wrapper.le(FinanceRecord::getRecordDate, endDate);  // record_date <= endDate
        }
        
        // 按日期倒序排列（最新的在前）
        wrapper.orderByDesc(FinanceRecord::getRecordDate)
               .orderByDesc(FinanceRecord::getCreateTime);
        
        return this.page(page, wrapper);
    }
    
    @Override
    public Long createRecord(FinanceRecord record, Long userId) {
        record.setUserId(userId);
        
        // 为什么需要校验账户和分类？
        // - 确保账户和分类属于当前用户
        // - 防止数据不一致
        // TODO: 可以添加账户和分类的校验逻辑
        
        this.save(record);
        return record.getId();
    }
    
    @Override
    public boolean updateRecord(FinanceRecord record, Long userId) {
        FinanceRecord existing = this.getById(record.getId());
        if (existing == null || existing.getDelFlag() == 1) {
            throw new BusinessException("记录不存在");
        }
        
        if (!existing.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此记录");
        }
        
        record.setUserId(userId);
        return this.updateById(record);
    }
    
    @Override
    public boolean deleteRecord(Long recordId, Long userId) {
        FinanceRecord record = this.getById(recordId);
        if (record == null || record.getDelFlag() == 1) {
            throw new BusinessException("记录不存在");
        }
        
        if (!record.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此记录");
        }
        
        return this.removeById(recordId);
    }
    
    @Override
    public BigDecimal sumAmount(Long userId, Integer recordType, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<FinanceRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceRecord::getUserId, userId)
               .eq(FinanceRecord::getRecordType, recordType)
               .eq(FinanceRecord::getDelFlag, 0);
        
        if (startDate != null) {
            wrapper.ge(FinanceRecord::getRecordDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(FinanceRecord::getRecordDate, endDate);
        }
        
        // 为什么使用 stream？
        // - 代码简洁
        // - 类型安全
        // - 易于理解
        List<FinanceRecord> records = this.list(wrapper);
        return records.stream()
                .map(FinanceRecord::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }
    
    @Override
    public Map<Long, BigDecimal> sumAmountByCategory(
            Long userId, 
            Integer recordType, 
            LocalDate startDate, 
            LocalDate endDate
    ) {
        LambdaQueryWrapper<FinanceRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceRecord::getUserId, userId)
               .eq(FinanceRecord::getRecordType, recordType)
               .eq(FinanceRecord::getDelFlag, 0);
        
        if (startDate != null) {
            wrapper.ge(FinanceRecord::getRecordDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(FinanceRecord::getRecordDate, endDate);
        }
        
        List<FinanceRecord> records = this.list(wrapper);
        
        // 为什么使用 stream 分组？
        // - 代码简洁
        // - 性能好（一次遍历完成）
        // - 易于理解
        return records.stream()
                .collect(Collectors.groupingBy(
                    FinanceRecord::getCategoryId,
                    Collectors.reducing(
                        BigDecimal.ZERO,
                        FinanceRecord::getAmount,
                        BigDecimal::add
                    )
                ));
    }
}
```

**关键点说明：**
1. **动态查询**：根据参数动态构建查询条件
2. **统计方法**：使用 stream API 进行数据统计
3. **分组统计**：按分类分组统计金额

---

## 4️⃣ 预算管理（FinanceBudget）

### 4.1 Mapper 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/mapper/FinanceBudgetMapper.java`

```java
package com.yct.livm.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.FinanceBudget;
import org.apache.ibatis.annotations.Mapper;

/**
 * 财务预算Mapper
 * 
 * @author Gx
 * @date 2026-01-23
 */
@Mapper
public interface FinanceBudgetMapper extends BaseMapper<FinanceBudget> {
}
```

---

### 4.2 Service 接口

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/service/IFinanceBudgetService.java`

```java
package com.yct.livm.common.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.FinanceBudget;

import java.util.List;

/**
 * 财务预算Service接口
 * 
 * @author Gx
 * @date 2026-01-23
 */
public interface IFinanceBudgetService extends IService<FinanceBudget> {
    
    /**
     * 获取用户的预算列表
     * 
     * @param userId 用户ID
     * @param budgetYear 年份（可选）
     * @param budgetMonth 月份（可选）
     * @return 预算列表
     */
    List<FinanceBudget> listByUserId(Long userId, Integer budgetYear, Integer budgetMonth);
    
    /**
     * 创建预算
     * 
     * @param budget 预算信息
     * @param userId 用户ID
     * @return 预算ID
     */
    Long createBudget(FinanceBudget budget, Long userId);
    
    /**
     * 更新预算
     * 
     * @param budget 预算信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean updateBudget(FinanceBudget budget, Long userId);
    
    /**
     * 删除预算（逻辑删除）
     * 
     * @param budgetId 预算ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean deleteBudget(Long budgetId, Long userId);
}
```

---

### 4.3 Service 实现类

**文件位置：** `livm-web-front/src/main/java/com/yct/livm/web/front/service/FinanceBudgetServiceImpl.java`

```java
package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.mapper.FinanceBudgetMapper;
import com.yct.livm.common.model.pojo.FinanceBudget;
import com.yct.livm.common.service.IFinanceBudgetService;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 财务预算Service实现类
 * 
 * @author Gx
 * @date 2026-01-23
 */
@Service
public class FinanceBudgetServiceImpl 
        extends ServiceImpl<FinanceBudgetMapper, FinanceBudget> 
        implements IFinanceBudgetService {
    
    @Override
    public List<FinanceBudget> listByUserId(Long userId, Integer budgetYear, Integer budgetMonth) {
        LambdaQueryWrapper<FinanceBudget> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceBudget::getUserId, userId)
               .eq(FinanceBudget::getDelFlag, 0);
        
        if (budgetYear != null) {
            wrapper.eq(FinanceBudget::getBudgetYear, budgetYear);
        }
        if (budgetMonth != null) {
            wrapper.eq(FinanceBudget::getBudgetMonth, budgetMonth);
        }
        
        wrapper.orderByDesc(FinanceBudget::getBudgetYear)
               .orderByDesc(FinanceBudget::getBudgetMonth)
               .orderByDesc(FinanceBudget::getCreateTime);
        
        return this.list(wrapper);
    }
    
    @Override
    public Long createBudget(FinanceBudget budget, Long userId) {
        budget.setUserId(userId);
        
        // 年度预算时，budgetMonth 应该为 NULL
        if (budget.getBudgetType() == 2 && budget.getBudgetMonth() != null) {
            budget.setBudgetMonth(null);
        }
        
        this.save(budget);
        return budget.getId();
    }
    
    @Override
    public boolean updateBudget(FinanceBudget budget, Long userId) {
        FinanceBudget existing = this.getById(budget.getId());
        if (existing == null || existing.getDelFlag() == 1) {
            throw new BusinessException("预算不存在");
        }
        
        if (!existing.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此预算");
        }
        
        budget.setUserId(userId);
        return this.updateById(budget);
    }
    
    @Override
    public boolean deleteBudget(Long budgetId, Long userId) {
        FinanceBudget budget = this.getById(budgetId);
        if (budget == null || budget.getDelFlag() == 1) {
            throw new BusinessException("预算不存在");
        }
        
        if (!budget.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此预算");
        }
        
        return this.removeById(budgetId);
    }
}
```

---

## 📋 执行步骤

### Step 1：创建 Mapper 接口

1. 在 `livm-common/src/main/java/com/yct/livm/common/mapper/` 目录下创建 4 个 Mapper 文件
2. 复制上面的代码到对应文件
3. 确保包名正确

---

### Step 2：创建 Service 接口

1. 在 `livm-common/src/main/java/com/yct/livm/common/service/` 目录下创建 4 个 Service 接口文件
2. 复制上面的代码到对应文件
3. 确保包名正确

---

### Step 3：创建 Service 实现类

1. 在 `livm-web-front/src/main/java/com/yct/livm/web/front/service/` 目录下创建 4 个 Service 实现类文件
2. 复制上面的代码到对应文件
3. 确保包名正确

---

### Step 4：编译检查

1. 使用 Maven 编译项目：`mvn clean compile`
2. 检查是否有编译错误
3. 修复所有错误

---

## ✅ 完成检查清单

- [ ] 4 个 Mapper 接口已创建
- [ ] 4 个 Service 接口已创建
- [ ] 4 个 Service 实现类已创建
- [ ] 所有代码编译通过
- [ ] 包名和文件路径正确

---

## 🔗 下一步

完成本阶段后，继续下一文档：
- `01-财务管家-开发指南-03-Controller层开发.md`

---

## 💡 常见问题

**Q1：为什么 Service 实现类放在 web-front 而不是 common？**
A：不同模块可能有不同的业务逻辑。接口定义在 common 可以复用，实现放在具体模块可以灵活定制。

**Q2：为什么使用 LambdaQueryWrapper 而不是普通 QueryWrapper？**
A：LambdaQueryWrapper 是类型安全的，编译时检查字段名，避免运行时错误。例如 `FinanceRecord::getUserId` 如果字段名写错，编译时就会报错。

**Q3：为什么统计方法使用 stream 而不是 SQL？**
A：对于简单的统计，stream 代码更简洁易读。如果数据量很大，可以考虑使用 SQL 聚合函数优化性能。

**Q4：为什么每个方法都要校验 user_id？**
A：安全考虑。确保用户只能操作自己的数据，防止数据越权访问。这是"零信任原则"的体现。
