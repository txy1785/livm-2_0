package com.yct.livm.web.front.service.impl;

import com.yct.livm.common.model.dto.FinanceAccountCreateDTO;
import com.yct.livm.common.model.dto.FinanceAccountUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceAccount;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 16:23
 * @Description:
 */
@SpringBootTest
public class FinanceAccountTest {

    @Autowired
    private FinanceAccountServiceImpl financeAccountService;

    @Test
    void listByUserId() {
        List<FinanceAccount> financeAccounts = financeAccountService.listByUserId(1L);
        financeAccounts.forEach(System.out::println);
        System.out.println("financeAccounts.get(0).getId() = " + financeAccounts.get(0).getId());

    }

    @Test
    void createAccount() {
        FinanceAccountCreateDTO createDTO = new FinanceAccountCreateDTO();
        createDTO.setAccountName("花呗");
        createDTO.setRemark("支付宝花呗");
        createDTO.setAccountType(2);
        Long account = financeAccountService.createAccount(createDTO, 1L);
        System.out.println("account = " + account);
    }

    @Test
    void updateAccount() {
        FinanceAccountUpDateDTO upDateDTO = new FinanceAccountUpDateDTO();
        System.out.println("=====修改前=====");
        FinanceAccount accountBefore = financeAccountService.getAccountById(5L, 1L);
        System.out.println("accountBefore = " + accountBefore);
        System.out.println("---------------");
        upDateDTO.setId(5L);
        upDateDTO.setAccountName("零钱通");
        upDateDTO.setAccountType(3);
        boolean success = financeAccountService.updateAccount(upDateDTO, 1L);
        System.out.println("success = " + success);
        System.out.println("=====修改后=====");
        FinanceAccount accountAfter = financeAccountService.getAccountById(5L, 1L);
        System.out.println("accountAfter = " + accountAfter);
        System.out.println("---------------");

    }

    @Test
    void deleteAccount() {
        financeAccountService.deleteAccount(3L, 2L);
    }
}
