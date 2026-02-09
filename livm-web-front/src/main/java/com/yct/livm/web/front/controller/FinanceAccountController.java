package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.dto.FinanceAccountCreateDTO;
import com.yct.livm.common.model.dto.FinanceAccountUpDateDTO;
import com.yct.livm.common.model.dto.TransferDTO;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IFinanceAccountService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/27 - 01 - 27 - 9:36
 * @Description: 财务账户Controller
 */
@Tag(name = "财务账户管理", description = "财务账户相关接口")
@RestController
@RequestMapping("/front/finance/accounts")
public class FinanceAccountController {

    @Autowired
    private IFinanceAccountService accountService;

    /**
     * 获取账户列表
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
     */
    @GetMapping("/{id}")
    public Result<FinanceAccount> getAccount(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();

        FinanceAccount account = accountService.getAccountById(id, userId);

        return Result.success(account);
    }

    /**
     * 创建账户
     */
    @PostMapping
    public Result<Long> createAccount(@Valid @RequestBody FinanceAccountCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Long accountId = accountService.createAccount(dto, userId);
        return Result.success(accountId);
    }

    /**
     * 更新账户
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateAccount(
            @PathVariable Long id,
            @Valid @RequestBody FinanceAccountUpDateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        dto.setId(id);
        boolean success = accountService.updateAccount(dto, userId);
        return Result.success(success);
    }

    /**
     * 逻辑删除账户
     */
    @Operation(summary = "删除账户", description = "逻辑删除账户")
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteAccount(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = accountService.deleteAccount(id, userId);
        return Result.success(success);
    }

    /**
     * 账户转账
     */
    @Operation(summary = "账户转账", description = "在账户间进行转账，自动更新双方账户余额并创建转账记录")
    @PostMapping("/transfer")
    public Result<Boolean> transfer(@Valid @RequestBody TransferDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = accountService.transfer(dto, userId);
        return Result.success(success);
    }


}
