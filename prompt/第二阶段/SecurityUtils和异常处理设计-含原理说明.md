# SecurityUtils 和异常处理设计（含原理说明）

## 📚 目录

1. [Spring Security 核心原理](#spring-security-核心原理)
2. [SecurityUtils 工具类设计](#securityutils-工具类设计)
3. [全局异常处理完善](#全局异常处理完善)
4. [完整实现代码](#完整实现代码)

---

## Spring Security 核心原理

### 1.1 SecurityContext 是什么？

**SecurityContext（安全上下文）**是 Spring Security 的核心概念，它存储了**当前请求的认证信息**。

#### 工作原理

```
用户请求 → Spring Security 过滤器链 → 验证Token → 设置SecurityContext → Controller处理请求
```

**关键点**：

- `SecurityContext` 是**线程本地变量**（ThreadLocal），每个请求线程都有自己独立的 SecurityContext
- 一旦在过滤器链中设置了认证信息，整个请求处理过程中都可以访问
- 请求结束后，线程销毁，SecurityContext 也随之清除

#### 为什么用 ThreadLocal？

```java
// ThreadLocal 保证每个线程有独立的 SecurityContext
// 线程1的 SecurityContext 不会影响线程2
ThreadLocal<SecurityContext> contextHolder = new ThreadLocal<>();
```

**好处**：
- ✅ **线程安全**：多用户并发请求时，不会互相干扰
- ✅ **自动清理**：请求结束后，线程销毁，内存自动释放
- ✅ **全局访问**：任何地方都可以通过 `SecurityContextHolder.getContext()` 获取

---

### 1.2 Authentication 对象（认证）

`Authentication`（认证对象）是 `SecurityContext` 中存储的核心数据，包含：

```java
public interface Authentication {
    // 用户身份（用户名、用户对象等）
    Object getPrincipal();
    
    // 凭证（密码、Token等，认证后通常为null）
    Object getCredentials();
    
    // 权限列表（角色、权限等）
    Collection<? extends GrantedAuthority> getAuthorities();
    
    // 是否已认证
    boolean isAuthenticated();
}
```

**在 JWT 认证中的使用**：
- `principal`：存储 `UserDetails` 对象（包含用户名）
- `credentials`：通常为 null（Token 已经验证过了）
- `authorities`：用户的权限列表（角色、菜单权限等）

---

### 1.3 SecurityContextHolder 的使用-（安全上下文持有器）

`SecurityContextHolder` 是获取 `SecurityContext` 的工具类：

```java
// 获取当前线程的 SecurityContext
SecurityContext context = SecurityContextHolder.getContext();

// 获取认证信息
Authentication authentication = context.getAuthentication();

// 获取用户信息
Object principal = authentication.getPrincipal();
```

**为什么这样设计？**
- **解耦**：Controller、Service 层不需要知道 Security 的具体实现
- **统一访问**：所有地方都用同样的方式获取用户信息
- **易于测试**：可以手动设置 SecurityContext 进行单元测试

---

## SecurityUtils 工具类设计

### 2.1 设计思路

**目标**：提供一个统一的工具类，封装从 `SecurityContext` 获取用户信息的逻辑。

**为什么需要封装？**
1. **代码复用**：避免在每个 Controller 中重复写获取逻辑
2. **统一处理**：统一处理"未登录"的情况
3. **易于维护**：如果以后改变获取方式，只需要修改一处
4. **类型安全**：统一返回类型，避免类型转换错误

---

### 2.2 实现方案

#### 方案A：从 Authentication.principal 获取（推荐）

**原理**：
- JWT 过滤器验证 Token 后，会将 `UserDetails` 对象设置到 `Authentication.principal`
- 我们可以从 `principal` 中获取用户信息

**优点**：
- ✅ 符合 Spring Security 标准做法
- ✅ 类型安全
- ✅ 可以获取完整的用户信息（用户名、权限等）

#### 方案B：从 JWT Token 中解析（备选）

**原理**：
- 从请求头中获取 Token
- 解析 Token 获取用户ID

**缺点**：
- ❌ 需要重复解析 Token（过滤器已经解析过了）
- ❌ 性能较差
- ❌ 代码重复

**结论**：**使用方案A**

---

### 2.3 完整实现代码

**文件位置**：`livm-common/src/main/java/com/yct/livm/common/utils/SecurityUtils.java`

```java
package com.yct.livm.common.utils;

import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;

/**
 * @Author: Gx
 * @Date: 2026/1/19 - 01 - 19 - 17:00
 * @Description: Security工具类（获取当前登录用户信息）
 * 
 * 原理说明：
 * 1. Spring Security 使用 SecurityContextHolder 存储当前请求的认证信息
 * 2. SecurityContext 是线程本地变量（ThreadLocal），每个请求线程独立
 * 3. JWT 过滤器验证 Token 后，会将 Authentication 设置到 SecurityContext
 * 4. 我们可以通过 SecurityContextHolder.getContext().getAuthentication() 获取认证信息
 * 5. Authentication.getPrincipal() 返回 UserDetails 对象（包含用户名等信息）
 */
public class SecurityUtils {
    
    /**
     * 获取当前登录用户名
     * 
     * 原理：
     * - SecurityContextHolder.getContext() 获取当前线程的 SecurityContext
     * - getAuthentication() 获取认证信息（如果未登录，返回 null）
     * - getPrincipal() 获取用户身份（通常是 UserDetails 对象）
     * - UserDetails.getUsername() 获取用户名
     * 
     * @return 用户名，如果未登录返回 null
     */
    public static String getCurrentUsername() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        
        // 未登录或匿名用户
        if (authentication == null || !authentication.isAuthenticated()) {
            return null;
        }
        
        // 获取用户身份
        Object principal = authentication.getPrincipal();
        
        // principal 可能是 UserDetails、String（用户名）或其他类型
        if (principal instanceof UserDetails) {
            return ((UserDetails) principal).getUsername();
        } else if (principal instanceof String) {
            return (String) principal;
        }
        
        return null;
    }
    
    /**
     * 获取当前登录用户ID
     * 
     * 原理：
     * - 由于 UserDetails 中通常不存储用户ID，我们需要从其他地方获取
     * - 方案1：从 JWT Token 中解析（需要注入 JwtUtils）
     * - 方案2：从 Authentication.details 中获取（JWT 过滤器可以设置）
     * - 方案3：根据用户名查询数据库（性能较差，不推荐）
     * 
     * 这里使用方案2：JWT 过滤器在设置 Authentication 时，将用户ID存储到 details 中
     * 
     * @return 用户ID，如果未登录抛出异常
     * @throws BusinessException 未登录时抛出
     */
    public static Long getCurrentUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        
        // 未登录检查
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }
        
        // 方案1：从 details 中获取（JWT 过滤器设置）
        Object details = authentication.getDetails();
        if (details instanceof Long) {
            return (Long) details;
        }
        
        // 方案2：从 principal 中获取（如果 UserDetails 扩展了用户ID）
        // 这里需要自定义 UserDetails 实现类，暂时不实现
        
        // 方案3：从 Token 中解析（需要注入 JwtUtils，但静态方法无法注入）
        // 暂时抛出异常，提示需要完善
        
        throw new BusinessException(ResultCode.UNAUTHORIZED, "无法获取当前用户ID，请检查认证配置");
    }
    
    /**
     * 获取当前认证信息
     * 
     * @return Authentication 对象，如果未登录返回 null
     */
    public static Authentication getCurrentAuthentication() {
        return SecurityContextHolder.getContext().getAuthentication();
    }
    
    /**
     * 检查当前用户是否已登录
     * 
     * @return true-已登录，false-未登录
     */
    public static boolean isAuthenticated() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        return authentication != null 
                && authentication.isAuthenticated() 
                && !"anonymousUser".equals(authentication.getPrincipal());
    }
    
    /**
     * 检查当前用户是否有指定权限
     * 
     * 原理：
     * - Authentication.getAuthorities() 返回权限列表
     * - 检查权限列表中是否包含指定权限
     * 
     * @param authority 权限字符串（如 "ROLE_ADMIN" 或 "user:create"）
     * @return true-有权限，false-无权限
     */
    public static boolean hasAuthority(String authority) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated()) {
            return false;
        }
        
        return authentication.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals(authority));
        /*
        .anyMatch(...)
        这是 Stream 的终止操作（核心判断逻辑），作用是：
        遍历流中的每一个元素（即每一个权限）；
        判断是否存在至少一个元素满足括号内的条件；
        是 “短路操作”：只要找到第一个满足条件的元素，就立即返回 true，无需遍历全部（性能优化）；如果遍历完所有元素都不满足，返回 false。
        */
    }
}
```

---

### 2.4 为什么 getCurrentUserId() 需要特殊处理？

**问题**：`UserDetails` 接口中没有 `getUserId()` 方法，只有 `getUsername()`。

**解决方案**：

#### 方案1：扩展 UserDetails（推荐，后续实现）

创建自定义的 `UserDetails` 实现类：

```java
public class CustomUserDetails implements UserDetails {
    private Long userId;  // 添加用户ID字段
    private String username;
    // ... 其他字段
    
    public Long getUserId() {
        return userId;
    }
}
```

然后在 JWT 过滤器中设置：

```java
CustomUserDetails userDetails = new CustomUserDetails();
userDetails.setUserId(userId);
userDetails.setUsername(username);

Authentication authentication = new UsernamePasswordAuthenticationToken(
    userDetails, null, authorities);
```

#### 方案2：使用 Authentication.details（临时方案）

JWT 过滤器设置：

```java
Authentication authentication = new UsernamePasswordAuthenticationToken(
    userDetails, null, authorities);
authentication.setDetails(userId);  // 将用户ID存储到 details
```

**当前实现**：使用方案2（临时），后续可以改为方案1。

---

## 全局异常处理完善

### 3.1 Spring Security 异常类型

Spring Security 会抛出以下异常：

1. **AuthenticationException**（认证异常）
   - `BadCredentialsException`：用户名或密码错误
   - `UsernameNotFoundException`：用户不存在
   - `AccountExpiredException`：账户已过期
   - `DisabledException`：账户已禁用
   - `LockedException`：账户已锁定

2. **AccessDeniedException**（授权异常）
   - 用户已登录，但没有权限访问资源

3. **其他异常**
   - `JwtException`：JWT Token 相关异常

---

### 3.2 异常处理设计原理

#### 为什么需要统一处理？

1. **统一响应格式**：所有异常都返回 `Result<T>` 格式
2. **友好错误信息**：将技术异常转换为用户友好的提示
3. **日志记录**：统一记录异常日志，便于排查问题
4. **安全考虑**：不暴露系统内部错误信息

#### 处理流程

```
Spring Security 抛出异常 
    ↓
GlobalExceptionHandler 捕获 
    ↓
转换为 Result 格式 
    ↓
返回给前端
```

---

### 3.3 完善 ExceptionMessage

**文件位置**：`livm-common/src/main/java/com/yct/livm/common/constant/ExceptionMessage.java`

```java
package com.yct.livm.common.constant;

/**
 * @Author: Gx
 * @Date: 2026/1/19 - 01 - 19 - 15:49
 * @Description: 异常消息常量类
 * 
 * 设计原则：
 * 1. 只存储会在多个地方复用的消息
 * 2. 业务规则相关的消息（如时间校验）
 * 3. 权限相关的统一消息
 * 4. DTO 验证消息不需要放在这里（直接写在注解上更清晰）
 */
public class ExceptionMessage {
    
    // ========== 任务模块 ==========
    /** 开始时间不能晚于结束时间 */
    public static final String START_TIME_NOT_IS_AFTER_END_TIME = "开始时间不能晚于结束时间";
    
    // ========== 日程模块 ==========
    /** 无权访问该日程 */
    public static final String FORBIDDEN_GET_SCHEDULE = "无权访问该日程";
    
    /** 无权访问该任务 */
    public static final String FORBIDDEN_GET_TASK = "无权访问该任务";
    
    // ========== 认证授权模块 ==========
    /** Token 已过期 */
    public static final String TOKEN_EXPIRED = "Token 已过期，请重新登录";
    
    /** Token 无效 */
    public static final String TOKEN_INVALID = "Token 无效，请重新登录";
    
    /** 未登录或 Token 已失效 */
    public static final String UNAUTHORIZED = "未登录或 Token 已失效，请先登录";
    
    /** 无权限访问该资源 */
    public static final String FORBIDDEN = "无权限访问该资源";
    
    /** 用户名或密码错误 */
    public static final String BAD_CREDENTIALS = "用户名或密码错误";
    
    /** 账户已被禁用 */
    public static final String ACCOUNT_DISABLED = "账户已被禁用，请联系管理员";
    
    /** 账户已被锁定 */
    public static final String ACCOUNT_LOCKED = "账户已被锁定，请联系管理员";
    
    /** 账户已过期 */
    public static final String ACCOUNT_EXPIRED = "账户已过期，请联系管理员";
}
```

---

### 3.4 完善 GlobalExceptionHandler

**文件位置**：`livm-common/src/main/java/com/yct/livm/common/exception/GlobalExceptionHandler.java`

```java
package com.yct.livm.common.exception;

import com.yct.livm.common.constant.ExceptionMessage;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.model.vo.Result;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.JwtException;
import jakarta.validation.ConstraintViolation;
import jakarta.validation.ConstraintViolationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.AccountExpiredException;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.DisabledException;
import org.springframework.security.authentication.LockedException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.validation.BindException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.Set;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:51
 * @Description: 全局异常处理器
 * 
 * 设计原理：
 * 1. @RestControllerAdvice：作用于所有 @RestController，统一处理异常
 * 2. @ExceptionHandler：指定处理的异常类型
 * 3. @ResponseStatus：设置 HTTP 状态码（可选，也可以返回 200，用 Result.code 表示错误）
 * 
 * 异常处理优先级：
 * 1. 具体异常（如 BusinessException）优先于通用异常（Exception）
 * 2. Spring Security 异常会被 Security 过滤器先处理，但我们可以在这里再次处理
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger logger = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    /**
     * 处理业务异常
     * 
     * 原理：
     * - BusinessException 是我们自定义的业务异常
     * - 包含 code 和 message，直接转换为 Result
     * - 返回 HTTP 200，用 Result.code 表示错误类型
     */
    @ExceptionHandler(BusinessException.class)
    @ResponseStatus(HttpStatus.OK)
    public Result<?> handleBusinessException(BusinessException e) {
        logger.warn("业务异常: {}", e.getMessage());
        return Result.error(e.getCode(), e.getMessage());
    }

    /**
     * 处理参数验证异常（@RequestBody + @Valid）
     * 
     * 原理：
     * - @Valid 验证失败时，Spring 抛出 MethodArgumentNotValidException
     * - 从 BindingResult 中获取所有字段错误
     * - 拼接错误消息返回给前端
     */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Result<?> handleMethodArgumentNotValidException(MethodArgumentNotValidException e) {
        String message = e.getBindingResult().getFieldErrors().stream()
                .map(FieldError::getDefaultMessage)
                .collect(Collectors.joining(", "));
        logger.warn("参数验证失败: {}", message);
        return Result.error(ResultCode.BAD_REQUEST.getCode(), message);
    }

    /**
     * 处理参数绑定异常（@ModelAttribute + @Valid）
     */
    @ExceptionHandler(BindException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Result<?> handleBindException(BindException e) {
        String message = e.getBindingResult().getFieldErrors().stream()
                .map(FieldError::getDefaultMessage)
                .collect(Collectors.joining(", "));
        logger.warn("参数绑定失败: {}", message);
        return Result.error(ResultCode.BAD_REQUEST.getCode(), message);
    }

    /**
     * 处理约束违反异常（@PathVariable、@RequestParam 等）
     * 
     * 原理：
     * - 使用 @Validated 验证方法参数时，验证失败抛出此异常
     * - 从 ConstraintViolation 中获取错误消息
     */
    @ExceptionHandler(ConstraintViolationException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Result<?> handleConstraintViolationException(ConstraintViolationException e) {
        Set<ConstraintViolation<?>> violations = e.getConstraintViolations();
        String message = violations.stream()
                .map(ConstraintViolation::getMessage)
                .collect(Collectors.joining(", "));
        logger.warn("约束违反: {}", message);
        return Result.error(ResultCode.BAD_REQUEST.getCode(), message);
    }

    // ========== Spring Security 异常处理 ==========

    /**
     * 处理认证异常（未登录、Token 无效等）
     * 
     * 原理：
     * - Spring Security 验证失败时抛出 AuthenticationException
     * - 这是一个父类，包含多种子异常（BadCredentialsException、DisabledException 等）
     * - 我们需要根据具体异常类型返回不同的错误消息
     * 
     * 为什么返回 401？
     * - HTTP 401 Unauthorized：表示"未认证"（需要登录）
     * - HTTP 403 Forbidden：表示"已认证但无权限"
     */
    @ExceptionHandler(AuthenticationException.class)
    @ResponseStatus(HttpStatus.UNAUTHORIZED)
    public Result<?> handleAuthenticationException(AuthenticationException e) {
        logger.warn("认证失败: {}", e.getMessage());
        
        // 根据异常类型返回不同的错误消息
        if (e instanceof BadCredentialsException) {
            return Result.error(ResultCode.USERNAME_OR_PASSWORD_ERROR);
        } else if (e instanceof DisabledException) {
            return Result.error(ResultCode.USER_DISABLED);
        } else if (e instanceof AccountExpiredException) {
            return Result.error(ResultCode.UNAUTHORIZED.getCode(), ExceptionMessage.ACCOUNT_EXPIRED);
        } else if (e instanceof LockedException) {
            return Result.error(ResultCode.UNAUTHORIZED.getCode(), ExceptionMessage.ACCOUNT_LOCKED);
        }
        
        // 其他认证异常
        return Result.error(ResultCode.UNAUTHORIZED);
    }

    /**
     * 处理授权异常（已登录但无权限）
     * 
     * 原理：
     * - 用户已登录，但尝试访问没有权限的资源时抛出
     * - 返回 403 Forbidden
     */
    @ExceptionHandler(AccessDeniedException.class)
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public Result<?> handleAccessDeniedException(AccessDeniedException e) {
        logger.warn("无权限访问: {}", e.getMessage());
        return Result.error(ResultCode.FORBIDDEN);
    }

    /**
     * 处理 JWT 相关异常
     * 
     * 原理：
     * - JWT Token 解析失败、过期等异常
     * - 这些异常通常在 JWT 过滤器中抛出
     * - 我们需要捕获并返回友好的错误信息
     */
    @ExceptionHandler(JwtException.class)
    @ResponseStatus(HttpStatus.UNAUTHORIZED)
    public Result<?> handleJwtException(JwtException e) {
        logger.warn("JWT 异常: {}", e.getMessage());
        
        if (e instanceof ExpiredJwtException) {
            return Result.error(ResultCode.UNAUTHORIZED.getCode(), ExceptionMessage.TOKEN_EXPIRED);
        }
        
        return Result.error(ResultCode.UNAUTHORIZED.getCode(), ExceptionMessage.TOKEN_INVALID);
    }

    /**
     * 处理其他所有异常
     * 
     * 原理：
     * - 这是"兜底"异常处理器
     * - 捕获所有未被上面处理器处理的异常
     * - 记录详细日志，但返回通用错误信息（避免暴露系统内部错误）
     */
    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public Result<?> handleException(Exception e) {
        // 记录详细异常信息到日志（包含堆栈）
        logger.error("系统异常", e);
        
        // 返回通用错误信息（不暴露系统内部错误）
        return Result.error(ResultCode.INTERNAL_SERVER_ERROR);
    }
}
```

---

## 完整实现代码

### 4.1 SecurityUtils 完整代码

见上面的 2.3 节。

### 4.2 使用示例

**在 Controller 中使用**：

```java
@RestController
@RequestMapping("/front/task")
public class TaskController {
    
    @Autowired
    private ITaskService taskService;
    
    /**
     * 分页查询任务列表
     */
    @PostMapping("/list")
    public Result<IPage<Task>> list(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestBody TaskQueryDTO queryDTO) {
        
        // 使用 SecurityUtils 获取当前用户ID
        Long userId = SecurityUtils.getCurrentUserId();  // 改：使用工具类
        
        if (queryDTO == null) {
            queryDTO = new TaskQueryDTO();
        }
        queryDTO.setUserId(userId);
        
        IPage<Task> page = taskService.pageTasks(pageNum, pageSize, queryDTO);
        return Result.success(page);
    }
    
    // ... 其他方法类似，都用 SecurityUtils.getCurrentUserId()
}
```

---

## 📝 总结

### 核心原理

1. **SecurityContext 是线程本地变量**：每个请求线程独立，保证线程安全
2. **Authentication 存储认证信息**：包含用户身份、权限等
3. **SecurityContextHolder 提供访问入口**：统一获取当前请求的认证信息
4. **异常处理统一化**：所有异常都转换为 Result 格式返回

### 设计优势

1. **解耦**：Controller 不需要知道 Security 的具体实现
2. **统一**：所有地方都用同样的方式获取用户信息
3. **安全**：统一处理未登录情况，避免空指针异常
4. **易维护**：如果改变获取方式，只需要修改 SecurityUtils

### 下一步

1. 实现 JWT 过滤器，设置 Authentication.details = userId
2. 或者扩展 UserDetails，添加 getUserId() 方法
3. 测试异常处理是否正常工作

