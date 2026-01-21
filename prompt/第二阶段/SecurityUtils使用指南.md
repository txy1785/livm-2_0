# SecurityUtils 使用指南

## 📋 快速开始

### 1. 替换 Controller 中的 getCurrentUserId()

**修改前**：
```java
@RestController
@RequestMapping("/front/task")
public class TaskController {
    
    private Long getCurrentUserId() {
        return 1L; // 临时返回1
    }
    
    @PostMapping("/list")
    public Result<IPage<Task>> list(...) {
        queryDTO.setUserId(getCurrentUserId());
        ...
    }
}
```

**修改后**：
```java
@RestController
@RequestMapping("/front/task")
public class TaskController {
    
    // 删除 getCurrentUserId() 方法
    
    @PostMapping("/list")
    public Result<IPage<Task>> list(...) {
        Long userId = SecurityUtils.getCurrentUserId();  // 使用工具类
        queryDTO.setUserId(userId);
        ...
    }
}
```

---

## 🔧 使用示例

### 示例1：获取当前用户ID

```java
@PostMapping("/create")
public Result<Long> create(@Valid @RequestBody TaskDTO taskDTO) {
    Long userId = SecurityUtils.getCurrentUserId();  // 获取当前用户ID
    Long taskId = taskService.createTask(taskDTO, userId);
    return Result.success(taskId);
}
```

### 示例2：检查是否已登录

```java
@GetMapping("/profile")
public Result<User> getProfile() {
    if (!SecurityUtils.isAuthenticated()) {
        throw new BusinessException(ResultCode.UNAUTHORIZED);
    }
    String username = SecurityUtils.getCurrentUsername();
    // ... 查询用户信息
}
```

### 示例3：检查权限

```java
@DeleteMapping("/{id}")
public Result<Boolean> delete(@PathVariable Long id) {
    // 检查是否有删除权限
    if (!SecurityUtils.hasAuthority("task:delete")) {
        throw new BusinessException(ResultCode.FORBIDDEN);
    }
    // ... 执行删除
}
```

---

## ⚠️ 注意事项

### 1. getCurrentUserId() 当前限制

**当前实现**：从 `Authentication.details` 中获取用户ID

**前提条件**：JWT 过滤器需要设置 `authentication.setDetails(userId)`

**如果未设置**：会抛出 `BusinessException(ResultCode.UNAUTHORIZED)`

**后续优化**：可以扩展 `UserDetails`，添加 `getUserId()` 方法

### 2. 未登录时的行为

- `getCurrentUserId()`：**抛出异常**（因为需要用户ID，未登录无法继续）
- `getCurrentUsername()`：**返回 null**（允许未登录场景）
- `isAuthenticated()`：**返回 false**

### 3. 线程安全

`SecurityUtils` 是**线程安全**的，因为：
- `SecurityContextHolder` 使用 `ThreadLocal` 存储
- 每个请求线程有独立的 `SecurityContext`
- 多用户并发请求不会互相干扰

---

## 🧪 测试建议

### 单元测试示例

```java
@Test
void testGetCurrentUserId() {
    // 模拟已登录用户
    Authentication authentication = new UsernamePasswordAuthenticationToken(
        userDetails, null, authorities);
    authentication.setDetails(1L);  // 设置用户ID
    
    SecurityContextHolder.getContext().setAuthentication(authentication);
    
    Long userId = SecurityUtils.getCurrentUserId();
    assertEquals(1L, userId);
    
    // 清理
    SecurityContextHolder.clearContext();
}
```

---

## 📚 相关文档

- [SecurityUtils和异常处理设计-含原理说明.md](./SecurityUtils和异常处理设计-含原理说明.md)
- [第二阶段开发指南-04-权限控制和异常处理.md](./第二阶段开发指南-04-权限控制和异常处理.md)

