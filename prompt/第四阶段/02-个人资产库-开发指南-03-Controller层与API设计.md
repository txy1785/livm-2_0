## 个人资产库模块开发指南 - 03：Controller 层与 API 设计

> 本文档在 01、02 的基础上，整理出「个人资产库」需要使用/扩展的后端 API。  
> 原则：**最大程度复用现有 `FileController`，只在必要时小幅增强**，保证与你已经写好的后端代码风格一致。

---

## 🎯 本文目标

1. 梳理并确认个人资产库依赖的后端接口清单  
2. 在不破坏现有接口的前提下，为资产库补充查询能力（keyword + 时间范围）  
3. 设计前后端约定的参数格式（分页、时间、文件类型）  
4. 为前端 API 封装文档打好基础

---

## 1. 现有 `FileController` 能力回顾

**文件位置：** `livm-file/src/main/java/com/yct/livm/file/controller/FileController.java`

当前已有接口（只列出和资产库强相关的部分）：

- `POST /front/files/upload`
  - 上传文件，返回 `FileUploadDTO`（包含 id、url、thumbnailUrl、mimeType 等）
- `DELETE /front/files/{fileId}`
  - 删除当前用户的文件（内部做 userId 校验）
- `GET /front/files/{fileId}`
  - 获取单个文件的 `FileVO`
- `GET /front/files/list`
  - 分页查询用户文件，目前支持 `pageNum/pageSize/fileType`
- `GET /front/files/download/{fileId}`
  - 下载文件（Content-Disposition: attachment）
- `GET /front/files/access/{fileId}`
  - 预览文件（根据 MIME 类型直接展示）
- `GET /front/files/thumbnails/{fileId}`
  - 访问缩略图（如果没有就回退原图）

> 结论：  
> **个人资产库不需要新建一套 Controller**，直接在现有 `FileController` 上**小幅扩展 list 接口的查询参数**即可满足需求。

---

## 2. 分页列表接口的资产库化设计

个人资产库的主列表视图依赖的能力：

1. 分页：`pageNum` / `pageSize`  
2. 按文件类型过滤：`fileType`  
3. 按文件名关键字搜索：`keyword`  
4. 按上传时间范围过滤：`startTime` / `endTime`

### 2.1 后端接口签名设计

我们选择在**现有接口上直接扩展 Query 参数**：

```http
GET /front/files/list
```

**请求参数（Query）：**

- `pageNum`：页码，默认 1  
- `pageSize`：每页大小，默认 10  
- `fileType`：文件类型（可选，例如：IMAGE / DOC / VIDEO / OTHER）  
- `keyword`：文件名关键字（可选）  
- `startTime`：上传开始时间（可选，格式约定：`yyyy-MM-dd HH:mm:ss` 或 ISO 字符串）  
- `endTime`：上传结束时间（可选）

**响应数据：**

- `Result<IPage<FileVO>>`  
  - 与现有接口保持一致（records, total, current, pages ...）

### 2.2 Controller 目标代码示例

> 提示：你现在的 `listFiles` 方法是自己 new `FileQueryDTO` 并塞 `pageNum/pageSize/fileType`，我们在此基础上加上 keyword / 时间范围即可。

示例（目标样子，方便你对照修改）：

```java
@GetMapping("/list")
public Result<IPage<FileVO>> listFiles(
        @RequestParam(defaultValue = "1") Integer pageNum,
        @RequestParam(defaultValue = "10") Integer pageSize,
        @RequestParam(required = false) String fileType,
        @RequestParam(required = false) String keyword,
        @RequestParam(required = false) 
        @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime startTime,
        @RequestParam(required = false)
        @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime endTime
) {
    Long userId = SecurityUtils.getCurrentUserId();

    FileQueryDTO queryDTO = new FileQueryDTO();
    queryDTO.setPageNum(pageNum);
    queryDTO.setPageSize(pageSize);
    if (fileType != null && !fileType.isEmpty()) {
        queryDTO.setFileType(fileType);
    }
    if (keyword != null && !keyword.isEmpty()) {
        queryDTO.setKeyword(keyword.trim());
    }
    queryDTO.setStartTime(startTime);
    queryDTO.setEndTime(endTime);

    IPage<FileVO> page = fileService.listUserFiles(userId, queryDTO);
    return Result.success(page);
}
```

**几个关键点说明：**

- 仍然只用 `GET /front/files/list`，不额外增加新路径 → 减少前端改动成本  
- 时间格式用 `@DateTimeFormat` 指定固定格式，前端只要按约定字符串传即可  
- 所有条件都只是“可选增强”，不传时行为同之前版本保持一致

---

## 3. 上传 / 删除 / 预览接口说明（给前端用）

这部分后端你已经写完，这里主要是**给后续前端文档打注释基础**。

### 3.1 上传接口

- 方法：`POST /front/files/upload`  
- Content-Type：`multipart/form-data`  
- 表单字段：`file`（唯一必填）  
- 鉴权：需要登录（通过 JWT + SecurityConfig 已经统一处理）  

**响应：**

- 成功：`Result<FileUploadDTO>`，其中：
  - `id`：文件ID（后续删除/预览的主键）
  - `url`：文件访问 URL（一般是 `/api/files/...`，可用于 Markdown 等富文本引用）
  - `thumbnailUrl`：缩略图 URL（图片才有）
  - `fileSize` / `mimeType` / `fileType`：元信息

### 3.2 删除接口

- 方法：`DELETE /front/files/{fileId}`  
- 鉴权：需要登录 + 服务内部校验 `userId` 是否匹配（你已经实现）

行为：

- 文件不存在 → 抛业务异常（前端提示“文件不存在”即可）  
- userId 不匹配 → 抛业务异常（防越权）  
- 删除成功 → `Result<Boolean>`，true

### 3.3 预览与下载接口

- 预览：`GET /front/files/access/{fileId}`
  - 自动探测 `Content-Type`，适合 `<img>`、`<audio>`、`<video>` 直接引用
- 缩略图：`GET /front/files/thumbnails/{fileId}`
  - 如果缩略图不存在会自动回退到原图，前端可以统一用这一条
- 下载：`GET /front/files/download/{fileId}`
  - 带 `Content-Disposition: attachment`，触发浏览器“另存为”

> 对个人资产库前端来说，通常只需要：
>
> - 上传使用：`/front/files/upload`  
> - 列表/卡片使用：`FileVO.url` / `FileVO.thumbnailUrl` 直接绑定 `<img :src="">`  
> - 删除使用：`DELETE /front/files/{id}`  

---

## 4. 参数约定与前端配合

为了后续前端封装和调试方便，这里统一约定各个字段的“前端数据格式”：

- **分页**
  - `pageNum`：number
  - `pageSize`：number
- **文件类型 fileType**
  - 字符串枚举，由后端 `FileType` 枚举控制，例如：`IMAGE` / `DOC` / `VIDEO` / `OTHER`
  - 前端可以内建一个 type → 图标 的映射表
- **keyword**
  - 直接用字符串，Controller 会自动 `trim()` 并传给 Service
- **时间范围 startTime / endTime**
  - 格式：`yyyy-MM-dd HH:mm:ss`  
  - 前端可以用 `dayjs` 或 `Date` 格式化成字符串，再通过 `params` 传给后端

在后续的 **前端 API 封装文档** 中，会把这些约定体现在 TypeScript 类型和封装函数上。

---

## 5. 执行步骤 Checklist

### Step 1：更新 `FileController.listFiles`

1. 打开：`livm-file/src/main/java/com/yct/livm/file/controller/FileController.java`  
2. 找到 `listFiles` 方法（`GET /front/files/list`）  
3. 按本指南示例：
   - 在参数列表中增加：`keyword`、`startTime`、`endTime`（带 `@DateTimeFormat`）  
   - 使用新的字段填充 `FileQueryDTO`  
4. 确保老逻辑（pageNum/pageSize/fileType）不受影响

### Step 2：Maven 编译 + 简单测试

1. `mvn clean compile` 确保无编译错误  
2. 用 Apifox 测试几种情况：
   - 只传分页：结果和以前一致  
   - `fileType=IMAGE`：只返回图片文件  
   - `keyword=xxx`：只返回文件名含 xxx 的记录  
   - `startTime/endTime`：只返回指定时间段的文件  

### Step 3：准备前端对接

1. 在脑子里确认**前端调用方式**：
   - GET `/api/front/files/list` + `params: { pageNum, pageSize, fileType, keyword, startTime, endTime }`
2. 等下一篇前端 API 文档时，直接照这个接口签名写 TypeScript 封装

---

## 6. 本文小结 & 下一文档

本篇做了这些事情：

- 明确：**个人资产库直接复用现有 `FileController`，只增强 `/front/files/list` 查询参数**  
- 设计了兼容旧逻辑的 Query 参数：`fileType + keyword + startTime + endTime`  
- 给出了具体的 Controller 目标代码和参数格式约定

下一步建议阅读并实现：

- `02-个人资产库-开发指南-04-前端开发-01-API封装与路由配置.md`
  - 在 `livm-ui/src/api/` 下增加文件资产相关的 TS API 封装  
  - 在 `router/index.ts` 中为资产库页面预留路由（例如 `/assets` 或 `/files/library`）  

完成本篇后，你可以先把 Controller 按文档改好、测通 Apifox，再和我一起进入前端 API 封装部分。 

