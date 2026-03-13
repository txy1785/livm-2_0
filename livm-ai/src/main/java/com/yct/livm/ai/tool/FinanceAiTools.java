package com.yct.livm.ai.tool;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yct.livm.ai.model.AccountItem;
import com.yct.livm.ai.model.AiCardResponse;
import com.yct.livm.ai.model.CategoryItem;
import com.yct.livm.ai.model.FinanceDraftData;
import com.yct.livm.ai.model.UserAccountsData;
import com.yct.livm.ai.model.UserCategoriesData;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.common.model.pojo.FinanceCategory;
import com.yct.livm.common.model.pojo.FinanceRecord;
import com.yct.livm.web.front.mapper.FinanceAccountMapper;
import com.yct.livm.web.front.mapper.FinanceCategoryMapper;
import com.yct.livm.web.front.service.IFinanceAccountService;
import com.yct.livm.web.front.service.IFinanceRecordService;
import lombok.RequiredArgsConstructor;
import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

/**
 * AI 工具：用于提供账户/分类信息，并生成前端可识别的“记账草稿”卡片数据。
 *
 * 重要约束：
 * - 不进行记账数据写入；
 * - 不做用户身份/权限校验（由 Controller 层注入用户 ID）；
 * - 仅查询必要数据并组装 JSON/对象返回给上层。
 */
@Component
@RequiredArgsConstructor
public class FinanceAiTools {

    private final FinanceAccountMapper accountMapper;
    private final FinanceCategoryMapper categoryMapper;
    private final IFinanceAccountService accountService;
    private final IFinanceRecordService recordService;

    /**
     * ThreadLocal 保存当前请求的用户 ID。
     * 由 Controller 在调用工具前注入。
     */
    private static final InheritableThreadLocal<Long> USER_ID_CONTEXT = new InheritableThreadLocal<>();

    /**
     * 透传给工具的用户ID（由模型在调用工具时传入），避免异步线程丢失 ThreadLocal。
     */
    private static final InheritableThreadLocal<Long> TOOL_USER_ID_CONTEXT = new InheritableThreadLocal<>();

    /**
     * 设置用户 ID（由 Controller 调用）。
     */
    public static void setUserId(Long userId) {
        USER_ID_CONTEXT.set(userId);
    }

    /**
     * 获取当前用户 ID。
     */
    private static Long getUserId() {
        Long toolUserId = TOOL_USER_ID_CONTEXT.get();
        return toolUserId != null ? toolUserId : USER_ID_CONTEXT.get();
    }

    /**
     * 清理用户 ID（由 Controller 调用）。
     */
    public static void clearUserId() {
        USER_ID_CONTEXT.remove();
    }

    @Tool(name = "listAccounts", description = "获取当前可用的账户列表")
    public List<FinanceAccount> listAccounts(
            @ToolParam(description = "用户ID(必填)") Long userId
    ) {
        TOOL_USER_ID_CONTEXT.set(userId);
        Long resolvedUserId = getUserId();
        System.out.println("[AI] listAccounts userId=" + resolvedUserId);
        List<FinanceAccount> list = accountService.list();
        System.out.println("[AI] listAccounts total=" + (list != null ? list.size() : 0));
        TOOL_USER_ID_CONTEXT.remove();
        return list;
    }

    /**
     * 获取当前用户的账户列表。
     * 供 AI 选择 accountId 时参考。
     *
     * @return 用户账户列表数据
     */
    @Tool(name = "getUserAccounts", description = "获取当前用户账户列表，供记账场景选择账户")
    public UserAccountsData getUserAccounts(
            @ToolParam(description = "用户ID(必填)") Long userId
    ) {
        TOOL_USER_ID_CONTEXT.set(userId);
        Long resolvedUserId = getUserId();
        System.out.println("[AI] getUserAccounts userId=" + resolvedUserId);
        if (resolvedUserId == null) {
            return new UserAccountsData(Collections.emptyList());
        }

        try {
            LambdaQueryWrapper<FinanceAccount> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(FinanceAccount::getUserId, resolvedUserId)
                    .eq(FinanceAccount::getDelFlag, 0)
                    .orderByAsc(FinanceAccount::getSort)
                    .orderByDesc(FinanceAccount::getCreateTime);
            List<FinanceAccount> accounts = accountMapper.selectList(wrapper);

            List<AccountItem> accountList = accounts.stream()
                    .map(account -> new AccountItem(
                            account.getId(),
                            account.getAccountName(),
                            account.getAccountType()
                    ))
                    .collect(Collectors.toList());

            System.out.println("[AI] getUserAccounts size=" + accountList.size());
            return new UserAccountsData(accountList);
        } catch (Exception e) {
            System.out.println("[AI] getUserAccounts error=" + e.getMessage());
            return new UserAccountsData(Collections.emptyList());
        } finally {
            TOOL_USER_ID_CONTEXT.remove();
        }
    }

    /**
     * 获取当前用户的分类列表（可按收支类型过滤）。
     * 供 AI 选择 categoryId 时参考。
     *
     * @param recordType 记录类型：1-收入，2-支出
     * @return 用户分类列表数据
     */
    @Tool(name = "getUserCategories", description = "获取当前用户分类列表，支持按 recordType(1-收入,2-支出) 过滤")
    public UserCategoriesData getUserCategories(
            @ToolParam(description = "记录类型：1-收入，2-支出") Integer recordType
    ) {
        Long userId = getUserId();
        if (userId == null) {
            return new UserCategoriesData(Collections.emptyList());
        }

        try {
            LambdaQueryWrapper<FinanceCategory> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(FinanceCategory::getUserId, userId)
                    .eq(FinanceCategory::getDelFlag, 0);

            // 仅当 recordType 合法时才添加过滤条件
            if (recordType != null && (recordType == 1 || recordType == 2)) {
                wrapper.eq(FinanceCategory::getCategoryType, recordType);
            }

            wrapper.orderByAsc(FinanceCategory::getSort)
                    .orderByDesc(FinanceCategory::getCreateTime);

            List<FinanceCategory> categories = categoryMapper.selectList(wrapper);

            List<CategoryItem> categoryList = categories.stream()
                    .map(category -> new CategoryItem(
                            category.getId(),
                            category.getCategoryName(),
                            category.getCategoryType()
                    ))
                    .collect(Collectors.toList());

            return new UserCategoriesData(categoryList);
        } catch (Exception e) {
            return new UserCategoriesData(Collections.emptyList());
        }
    }

    /**
     * 准备记账草稿：将解析出的字段组装为固定结构的卡片响应对象。
     *
     * 返回示例：
     * {"action":"SHOW_FINANCE_RECORD_CARD","data":{"recordType":2,"amount":10.00,"recordDate":"2026-03-04","accountId":1,"categoryId":null,"remark":"午餐"}}
     */
    @Tool(name = "prepareFinanceRecordDraft", description = "根据用户自然语言生成记账确认卡片所需的草稿数据")
    public AiCardResponse<FinanceDraftData> prepareFinanceRecordDraft(
            @ToolParam(description = "记录类型：1-收入，2-支出") Integer recordType,
            @ToolParam(description = "金额") BigDecimal amount,
            @ToolParam(description = "记账日期，格式 YYYY-MM-DD") String recordDate,
            @ToolParam(description = "账户ID（字符串形式，便于模型传参）") String accountIdStr,
            @ToolParam(description = "分类ID（字符串形式，便于模型传参）") String categoryIdStr,
            @ToolParam(description = "备注") String remark
    ) {
        // 解析 accountId
        Long accountId = null;
        if (accountIdStr != null && !accountIdStr.trim().isEmpty()) {
            try {
                accountId = Long.parseLong(accountIdStr.trim());
            } catch (NumberFormatException e) {
                // 忽略非法值
            }
        }

        // 若未传 accountId，则尝试自动回填：优先默认账户，其次排序首个账户
        if (accountId == null) {
            Long userId = getUserId();
            if (userId != null) {
                try {
                    // 1) 优先默认账户（isDefault=1）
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
                        // 2) 兜底取排序首个账户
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
                    // 查询失败时保持 accountId 为 null
                }
            }
        }

        // 解析 categoryId
        Long categoryId = null;
        if (categoryIdStr != null && !categoryIdStr.trim().isEmpty()) {
            try {
                categoryId = Long.parseLong(categoryIdStr.trim());
            } catch (NumberFormatException e) {
                // 忽略非法值
            }
        }

        // 若未传 categoryId，则按 recordType 自动回填同类型分类
        // 优先“餐饮/饮食”这类高频分类，否则取排序首个分类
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
                        // 默认取首个分类
                        Long fallbackId = categories.get(0).getId();
                        // 若存在“餐饮/饮食”，优先使用该分类
                        for (FinanceCategory category : categories) {
                            String name = category.getCategoryName();
                            if ("餐饮".equals(name) || "饮食".equals(name)) {
                                fallbackId = category.getId();
                                break;
                            }
                        }
                        categoryId = fallbackId;
                    }
                } catch (Exception e) {
                    // 查询失败时保持 categoryId 为 null，交由前端继续选择
                }
            }
        }

        FinanceDraftData data = new FinanceDraftData(
                recordType,
                amount != null ? amount : BigDecimal.ZERO,
                recordDate != null ? recordDate : "",
                accountId,
                categoryId,
                remark != null ? remark : ""
        );
        return new AiCardResponse<>("SHOW_FINANCE_RECORD_CARD", data);
    }

    @Tool(name = "getBillByRecordType", description = "根据用户的要求，查询用户的收入账单或者支出账单")
    public AiCardResponse<List<FinanceRecord>> getBillByRecordType(
            @ToolParam(description = "记录类型：1-收入，2-支出") Integer recordType,
            @ToolParam(description = "用户ID(必填)") Long userId) {
        TOOL_USER_ID_CONTEXT.set(userId);
        Long resolvedUserId = getUserId();
        System.out.println("[AI] getBillByRecordType userId=" + resolvedUserId + ", recordType=" + recordType);
        try {
            List<FinanceRecord> records = recordService.getRecordByRecordType(recordType, resolvedUserId);
            System.out.println("[AI] getBillByRecordType total=" + (records != null ? records.size() : 0));
            return new AiCardResponse<>("SHOW_FINANCE_RECORD_BY_TYPE", records);
        } finally {
            TOOL_USER_ID_CONTEXT.remove();
        }
    }
}
