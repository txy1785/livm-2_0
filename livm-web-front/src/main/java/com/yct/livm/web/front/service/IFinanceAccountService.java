package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.FinanceAccountCreateDTO;
import com.yct.livm.common.model.dto.FinanceAccountUpDateDTO;
import com.yct.livm.common.model.dto.TransferDTO;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.web.front.controller.FinanceAccountController;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 14:10
 * @Description: 财务账户Service接口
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
     * @param accountDTO 账户信息（不包含 user_id）
     * @param userId 用户ID（由后端获取）
     * @return 账户ID
     */
    Long createAccount(FinanceAccountCreateDTO accountDTO, Long userId);

    /**
     * 更新账户
     *
     * @param accountDTO 账户信息
     * @param userId 用户ID（用于权限校验）
     * @return 是否成功
     */
    boolean updateAccount(FinanceAccountUpDateDTO accountDTO, Long userId);

    /**
     * 删除账户（逻辑删除）
     *
     * @param accountId 账户ID
     * @param userId 用户ID（用于权限校验）
     * @return 是否成功
     */
    boolean deleteAccount(Long accountId, Long userId);

    /**
     * 根据id获取账户对象
     * @param accountId 账户ID
     * @param userId 用户ID
     * @return
     */
    FinanceAccount getAccountById(Long accountId, Long userId);

    /**
     * 账户转账
     * @param dto 转账信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean transfer(TransferDTO dto, Long userId);
}
