package com.yct.livm.ai.tool;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.common.model.pojo.FinanceCategory;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.front.mapper.FinanceAccountMapper;
import com.yct.livm.web.front.mapper.FinanceCategoryMapper;
import com.yct.livm.web.front.service.IFinanceAccountService;
import lombok.RequiredArgsConstructor;
import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * AI 工具：用于根据解析出的财务记录信息，生成前端可识别的"财务记录草稿"JSON 指令。
 *
 * 重要约束：
 * - 不进行任何数据库写入操作；
 * - 不做用户身份 / 权限校验（由 Controller 层注入用户ID）；
 * - 仅根据入参组装 JSON 字符串，供前端渲染确认卡片。
 */
@Component
@RequiredArgsConstructor
public class FinanceAiTools {

    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();
    
    private final FinanceAccountMapper accountMapper;
    private final FinanceCategoryMapper categoryMapper;
    private final IFinanceAccountService accountService;

    /**
     * ThreadLocal 存储当前请求的用户ID
     * 由 Controller 层在请求开始时设置，请求结束时清理
     */
    private static final ThreadLocal<Long> USER_ID_CONTEXT = new ThreadLocal<>();

    /**
     * 设置当前用户ID（由 Controller 调用）
     */
    public static void setUserId(Long userId) {
        USER_ID_CONTEXT.set(userId);
    }

    /**
     * 获取当前用户ID
     */
    private static Long getUserId() {
        return USER_ID_CONTEXT.get();
    }

    /**
     * 清理用户ID上下文（由 Controller 调用）
     */
    public static void clearUserId() {
        USER_ID_CONTEXT.remove();
    }

    @Tool(name = "listAccounts", description = "查询当前用户的所有账户列表，用于显示用户所有的账户信息")
    public List<FinanceAccount> listAccounts() {
        List<FinanceAccount> list = accountService.list();
        return list;
    }

    /**
     * 查询当前用户的所有账户列表
     * 供 AI 匹配用户提到的账户名称
     *
     * @return JSON 字符串，包含账户列表，格式：{"accounts":[{"id":1,"name":"支付宝","type":2},...]}
     */
    @Tool(name = "getUserAccounts", description = "查询当前用户的所有账户列表，用于匹配用户提到的账户名称")
    public String getUserAccounts() {
        Long userId = getUserId();
        if (userId == null) {
            return "{\"accounts\":[]}";
        }

        try {
            LambdaQueryWrapper<FinanceAccount> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(FinanceAccount::getUserId, userId)
                    .eq(FinanceAccount::getDelFlag, 0)
                    .orderByAsc(FinanceAccount::getSort)
                    .orderByDesc(FinanceAccount::getCreateTime);
            List<FinanceAccount> accounts = accountMapper.selectList(wrapper);
            
            List<Map<String, Object>> accountList = accounts.stream()
                    .map(account -> {
                        Map<String, Object> map = new HashMap<>();
                        map.put("id", account.getId());
                        map.put("name", account.getAccountName());
                        map.put("type", account.getAccountType());
                        return map;
                    })
                    .collect(Collectors.toList());

            Map<String, Object> result = new HashMap<>();
            result.put("accounts", accountList);
            return OBJECT_MAPPER.writeValueAsString(result);
        } catch (Exception e) {
            // 发生异常时返回空列表
            return "{\"accounts\":[]}";
        }
    }

    /**
     * 查询当前用户的分类列表（按记录类型）
     * 供 AI 匹配用户提到的分类名称
     *
     * @param recordType 记录类型：1-收入，2-支出
     * @return JSON 字符串，包含分类列表，格式：{"categories":[{"id":1,"name":"餐饮","type":2},...]}
     */
    @Tool(name = "getUserCategories", description = "查询当前用户的分类列表，用于匹配用户提到的分类名称。参数 recordType：1-收入，2-支出")
    public String getUserCategories(
            @ToolParam(description = "记录类型：1-收入，2-支出") Integer recordType
    ) {
        Long userId = getUserId();
        if (userId == null) {
            return "{\"categories\":[]}";
        }

        try {
            LambdaQueryWrapper<FinanceCategory> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(FinanceCategory::getUserId, userId)
                    .eq(FinanceCategory::getDelFlag, 0);
            
            // 如果 recordType 不为空，添加类型过滤
            if (recordType != null && (recordType == 1 || recordType == 2)) {
                wrapper.eq(FinanceCategory::getCategoryType, recordType);
            }
            
            wrapper.orderByAsc(FinanceCategory::getSort)
                    .orderByDesc(FinanceCategory::getCreateTime);
            
            List<FinanceCategory> categories = categoryMapper.selectList(wrapper);

            List<Map<String, Object>> categoryList = categories.stream()
                    .map(category -> {
                        Map<String, Object> map = new HashMap<>();
                        map.put("id", category.getId());
                        map.put("name", category.getCategoryName());
                        map.put("type", category.getCategoryType());
                        return map;
                    })
                    .collect(Collectors.toList());

            Map<String, Object> result = new HashMap<>();
            result.put("categories", categoryList);
            return OBJECT_MAPPER.writeValueAsString(result);
        } catch (Exception e) {
            // 发生异常时返回空列表
            return "{\"categories\":[]}";
        }
    }

    /**
     * 准备财务记录草稿：将解析出的财务记录字段包装为固定结构的 JSON 字符串。
     *
     * 返回示例：
     * {"action":"SHOW_FINANCE_RECORD_CARD","data":{"recordType":2,"amount":10.00,"recordDate":"2026-03-04","accountId":1,"categoryId":null,"remark":"午饭"}}
     */
    @Tool(name = "prepareFinanceRecordDraft", description = "根据用户的自然语言请求生成财务记录确认卡片所需的草稿数据")
    public String prepareFinanceRecordDraft(
            @ToolParam(description = "记录类型：1-收入，2-支出") Integer recordType,
            @ToolParam(description = "金额，正数") BigDecimal amount,
            @ToolParam(description = "记录日期，格式为 YYYY-MM-DD") String recordDate,
            @ToolParam(description = "账户ID，可选，如果用户未指定则使用默认账户") String accountIdStr,
            @ToolParam(description = "分类ID，可选，如果没有值请传空字符串") String categoryIdStr,
            @ToolParam(description = "备注，可选") String remark
    ) {
        // 解析 accountId
        Long accountId = null;
        if (accountIdStr != null && !accountIdStr.trim().isEmpty()) {
            try {
                accountId = Long.parseLong(accountIdStr.trim());
            } catch (NumberFormatException e) {
                // 忽略解析错误
            }
        }
        
        // 如果 accountId 为空，按“默认账户 → 第一个账户”规则兜底选择
        if (accountId == null) {
            Long userId = getUserId();
            if (userId != null) {
                try {
                    // 1) 先取默认账户（isDefault=1）
                    LambdaQueryWrapper<FinanceAccount> defaultWrapper = new LambdaQueryWrapper<>();
                    defaultWrapper.eq(FinanceAccount::getUserId, userId)
                            .eq(FinanceAccount::getDelFlag, 0)
                            .eq(FinanceAccount::getIsDefault, 1)
                            .orderByAsc(FinanceAccount::getSort)
                            .orderByDesc(FinanceAccount::getCreateTime)
                            .last("LIMIT 1");
                    List<FinanceAccount> defaults = accountMapper.selectList(defaultWrapper);
                    if (!defaults.isEmpty()) {
                        accountId = defaults.get(0).getId();
                    } else {
                        // 2) 没有默认账户时，取第一个账户
                        LambdaQueryWrapper<FinanceAccount> firstWrapper = new LambdaQueryWrapper<>();
                        firstWrapper.eq(FinanceAccount::getUserId, userId)
                                .eq(FinanceAccount::getDelFlag, 0)
                                .orderByAsc(FinanceAccount::getSort)
                                .orderByDesc(FinanceAccount::getCreateTime)
                                .last("LIMIT 1");
                        List<FinanceAccount> accounts = accountMapper.selectList(firstWrapper);
                        if (!accounts.isEmpty()) {
                            accountId = accounts.get(0).getId();
                        }
                    }
                } catch (Exception e) {
                    // 忽略异常，accountId 保持为 null
                }
            }
        }

        Map<String, Object> root = new HashMap<>(2);
        root.put("action", "SHOW_FINANCE_RECORD_CARD");

        // 解析 categoryId
        Long categoryId = null;
        if (categoryIdStr != null && !categoryIdStr.trim().isEmpty()) {
            try {
                categoryId = Long.parseLong(categoryIdStr.trim());
            } catch (NumberFormatException e) {
                // 忽略解析错误
            }
        }

        // 如果 categoryId 仍然为空，为了兼容数据库非空约束，尝试选择一个默认分类：
        // 优先选择当前用户、当前记录类型下名称为“其他”或“未分类”的分类；如果没有，则取第一个分类。
        if (categoryId == null && recordType != null) {
            Long userId = getUserId();
            if (userId != null) {
                try {
                    LambdaQueryWrapper<FinanceCategory> wrapper = new LambdaQueryWrapper<>();
                    wrapper.eq(FinanceCategory::getUserId, userId)
                            .eq(FinanceCategory::getDelFlag, 0)
                            .eq(FinanceCategory::getCategoryType, recordType)
                            .orderByAsc(FinanceCategory::getSort)
                            .orderByDesc(FinanceCategory::getCreateTime);
                    List<FinanceCategory> categories = categoryMapper.selectList(wrapper);
                    if (!categories.isEmpty()) {
                        // 先取第一个
                        Long fallbackId = categories.get(0).getId();
                        // 再尝试查找名称为“其他”或“未分类”的分类
                        for (FinanceCategory category : categories) {
                            String name = category.getCategoryName();
                            if ("其他".equals(name) || "未分类".equals(name)) {
                                fallbackId = category.getId();
                                break;
                            }
                        }
                        categoryId = fallbackId;
                    }
                } catch (Exception e) {
                    // 忽略异常，categoryId 保持为 null，如仍然为空则插入时会失败，提示后端需要完善默认分类
                }
            }
        }

        Map<String, Object> data = new HashMap<>(6);
        data.put("recordType", recordType);
        data.put("amount", amount != null ? amount : BigDecimal.ZERO);
        data.put("recordDate", recordDate != null ? recordDate : "");
        data.put("accountId", accountId);
        data.put("categoryId", categoryId);
        data.put("remark", remark != null ? remark : "");

        root.put("data", data);

        try {
            return OBJECT_MAPPER.writeValueAsString(root);
        } catch (JsonProcessingException e) {
            // 理论上不会频繁发生，如发生则返回一个可被前端正常展示的错误信息
            return """
                    {"action":"SHOW_FINANCE_RECORD_CARD","data":{"recordType":2,"amount":0,"recordDate":"","accountId":null,"categoryId":null,"remark":"解析失败"}}
                    """;
        }
    }
}
