## 个人资产库模块开发指南 - 02：Mapper 与 Service 层增强

> 本文档在「01-模块概览与数据库设计」的基础上，**不新建表**，而是围绕现有的 `sys_file` / `FileServiceImpl` 做“个人资产库视角”的查询增强：支持关键字搜索、时间范围过滤，同时保持和现有接口的兼容。

---

## 🎯 本文目标

1. 扩展 `FileQueryDTO`，支持个人资产库需要的筛选维度  
2. 增强 `FileServiceImpl.listUserFiles`，实现更丰富的查询能力  
3. 保持所有查询严格按 `user_id` 隔离，符合零信任原则  
4. 不破坏已有接口和前端调用（向后兼容）

---

## 1. 当前代码回顾（只读，不改动）

### 1.1 文件查询 DTO（当前版本）

```startLine:endLine:livm-common/src/main/java/com/yct/livm/common/model/dto/FileQueryDTO.java
// 当前 FileQueryDTO：仅包含 fileType + 分页信息
```

可以看到，目前查询条件只有：

- `fileType`（字符串）
- `pageNum` / `pageSize`

### 1.2 文件分页查询 Service（当前版本）

```startLine:endLine:livm-file/src/main/java/com/yct/livm/file/service/impl/FileServiceImpl.java
// 片段：listUserFiles 当前实现，按 userId + delFlag 过滤，并按创建时间倒序
```

关键逻辑（用文字概括）：

- 只查当前用户：`wrapper.eq(SysFile::getUserId, userId)`
- 只查未删除：`wrapper.eq(SysFile::getDelFlag, 0)`
- 可选按 `fileType` 精确匹配
- 按 `createTime` 倒序排序

> 这套实现对“通用文件列表”是足够的，但对“个人资产库”的产品体验来说，缺少：
>
> - 文件名关键字搜索
> - 上传时间范围过滤
> - （可选）业务来源过滤（例如只看资产库专门上传的文件）

---

## 2. 设计：在 DTO 层扩展查询能力（保持兼容）

我们选择在 `FileQueryDTO` 上做**向后兼容的扩展**，而不是新建 Asset 专用 DTO，原因：

- 现在已经有一套 `/front/files/list` 接口和前端调用，改 DTO 更容易复用  
- 新增字段都设置为 **可选**，老代码不传也不会影响行为  
- Service 层的增强逻辑可以统一放在 `FileServiceImpl.listUserFiles` 中，便于维护

### 2.1 修改 `FileQueryDTO`

**文件位置：** `livm-common/src/main/java/com/yct/livm/common/model/dto/FileQueryDTO.java`

在现有字段基础上，新增三个可选字段：

- `keyword`：按文件名模糊搜索  
- `startTime` / `endTime`：按上传时间范围过滤  

示例修改（**这是目标代码，你可以对照实际文件修改**）：

```java
package com.yct.livm.common.model.dto;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 文件查询DTO
 *
 * 用于通用文件列表查询，同时为「个人资产库」提供更丰富的筛选能力。
 */
@Data
public class FileQueryDTO {

    /**
     * 文件类型（可选）
     * 例如：IMAGE / VIDEO / DOC / OTHER
     * 由后端 FileType 枚举转换而来
     */
    private String fileType;

    /**
     * 文件名关键字（可选）
     * 将用于 original_filename 的模糊匹配：LIKE %keyword%
     */
    private String keyword;

    /**
     * 上传开始时间（可选）
     * 用于过滤 create_time >= startTime
     */
    private LocalDateTime startTime;

    /**
     * 上传结束时间（可选）
     * 用于过滤 create_time <= endTime
     */
    private LocalDateTime endTime;

    /**
     * 页码
     */
    private Integer pageNum = 1;

    /**
     * 每页大小
     */
    private Integer pageSize = 10;
}
```

**为什么用 `LocalDateTime`？**

- 后端内部处理更自然，可以直接和 `create_time`（通常是 `datetime`）比较  
- Controller 层可以通过 `@DateTimeFormat` 或 `@JsonFormat` + 前端约定格式进行转换  
- 与你在其他模块（财务、健康追踪）中采用的时间处理方式保持一致

> 注意：这一步只改 DTO，不动任何 Service/Controller，项目仍然可以正常编译运行。

---

## 3. 增强 `FileServiceImpl.listUserFiles` 查询逻辑

**文件位置：** `livm-file/src/main/java/com/yct/livm/file/service/impl/FileServiceImpl.java`

当前方法（局部）逻辑是：

- `userId + delFlag` 过滤  
- 可选 `fileType` 等于匹配  
- 按 `createTime` 倒序排序  
- 分页后把 `SysFile` 转成 `FileVO`

我们在此基础上增加三类过滤：

1. `keyword` → `originalFilename LIKE %keyword%`  
2. `startTime` / `endTime` → `create_time` 范围过滤  
3. 为将来 `bizModule` 预留扩展位（本轮可以不实现）

### 3.1 推荐实现示例

目标代码示例（只展示 `listUserFiles` 方法）：

```java
@Override
public IPage<FileVO> listUserFiles(Long userId, FileQueryDTO queryDTO) {
    Page<SysFile> page = new Page<>(queryDTO.getPageNum(), queryDTO.getPageSize());

    LambdaQueryWrapper<SysFile> wrapper = new LambdaQueryWrapper<>();
    // 1. 用户维度 + 未删除：零信任前提条件
    wrapper.eq(SysFile::getUserId, userId)
            .eq(SysFile::getDelFlag, 0);

    // 2. 文件类型过滤（可选）
    if (queryDTO.getFileType() != null && !queryDTO.getFileType().isEmpty()) {
        wrapper.eq(SysFile::getFileType, queryDTO.getFileType());
    }

    // 3. 文件名关键字过滤（可选，模糊匹配）
    if (queryDTO.getKeyword() != null && !queryDTO.getKeyword().isEmpty()) {
        wrapper.like(SysFile::getOriginalFilename, queryDTO.getKeyword().trim());
    }

    // 4. 上传时间范围过滤（可选）
    if (queryDTO.getStartTime() != null) {
        wrapper.ge(SysFile::getCreateTime, queryDTO.getStartTime());
    }
    if (queryDTO.getEndTime() != null) {
        wrapper.le(SysFile::getCreateTime, queryDTO.getEndTime());
    }

    // TODO 如后续为 sys_file 增加 bizModule 字段，可在这里增加：
    // if (queryDTO.getBizModule() != null) {
    //     wrapper.eq(SysFile::getBizModule, queryDTO.getBizModule());
    // }

    // 5. 排序：按创建时间倒序（最新的在前面）
    wrapper.orderByDesc(SysFile::getCreateTime);

    Page<SysFile> filePage = this.page(page, wrapper);

    // 6. 转换为 VO
    Page<FileVO> voPage = new Page<>(filePage.getCurrent(), filePage.getSize(), filePage.getTotal());
    voPage.setRecords(filePage.getRecords().stream().map(file -> {
        FileVO fileVO = new FileVO();
        BeanUtils.copyProperties(file, fileVO);
        return fileVO;
    }).toList());

    return voPage;
}
```

**说明重点：**

- 所有新增过滤条件都是“**可选**”的：前端不传就不生效，完全兼容旧逻辑  
- 用户隔离依然依赖 `userId + delFlag` 两个条件，不受影响  
- 关键字搜索只针对 `originalFilename`，简单直观，性能也可接受（后期如有需要再加索引或改造）

---

## 4. 与 Controller 的配合（预告）

当前 `FileController.listFiles` 的方法签名大致是：

```startLine:endLine:livm-file/src/main/java/com/yct/livm/file/controller/FileController.java
// 片段：GET /front/files/list 接收 pageNum/pageSize/fileType，内部自己 new FileQueryDTO
```

你现在是用 `GET /front/files/list` + `pageNum/pageSize/fileType` 三个 query 参数，然后在 Controller 里 new 一个 `FileQueryDTO`、塞值后调用 Service。

在“个人资产库”的视角下，我们会在后续的 **Controller & 前端 API 文档** 中做两件事情：

1. **继续保留当前简单三参数接口**，兼容老前端调用  
2. 为个人资产库页面提供**更强的查询入口**，例如：
   - `GET /front/files/list` 扩展更多 query 参数（`keyword`, `startTime`, `endTime`）  
   - 或者新增一个更语义化的接口别名（例如 `/front/asset/files`），内部仍然复用同一个 Service 查询

这里先不改 Controller，等下一份文档中统一设计 API 签名与前端 `request.ts` 封装的参数格式。

---

## 5. 执行步骤 Checklist

### Step 1：扩展 `FileQueryDTO`

1. 打开 `FileQueryDTO`  
2. 按本指南的示例增加 `keyword` / `startTime` / `endTime` 字段  
3. 导入 `java.time.LocalDateTime`  
4. 确保不删掉原有字段和默认值

### Step 2：增强 `FileServiceImpl.listUserFiles`

1. 打开 `FileServiceImpl`  
2. 在 `listUserFiles` 中，按本指南示例增加：
   - keyword → `like` 条件  
   - startTime / endTime → `ge` / `le` 条件  
3. 保证：
   - `userId` / `delFlag` 条件依然在最前面  
   - 排序依然用 `createTime` 倒序  

### Step 3：编译与简单自测

1. 执行 `mvn clean compile`，确保没有编译错误  
2. 用 Apifox 或 Postman 简单测试 `/front/files/list`：
   - 只传 `pageNum/pageSize` → 行为应与之前一致  
   - 加上 `fileType` → 只看到对应类型文件  
   - 加上 `keyword` → 只看到文件名包含关键字的文件  

> 暂时不用改前端，确保后端增强是**兼容旧接口**即可。

---

## 6. 本文小结 & 下一文档

本指南完成了：

- 在 DTO 层为个人资产库扩展了**关键字 + 时间范围**两个关键筛选维度  
- 在 Service 层实现了**以用户隔离为前提的多条件查询**，并保持所有改动向后兼容  
- 为后续的 Controller / 前端开发准备好了“数据入口”

下一步建议编写并实现：

- **`02-个人资产库-开发指南-03-Controller层与 API 设计.md`**  
  - 扩展 `/front/files/list` 的 query 参数映射  
  - 视情况新增一个更语义化的资产库入口（如 `/front/asset/files`），内部复用同一 Service  
  - 统一说明日期参数格式、分页规则、错误处理

完成本篇后，你可以先按文中的 Java 代码修改后端，跑一次编译 + 简单接口测试；如果你愿意，我也可以在你改完之后帮你针对实际代码做一次 code review。 

