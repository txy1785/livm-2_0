package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.FinanceAccountCreateDTO;
import com.yct.livm.common.model.dto.FinanceAccountUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.web.front.mapper.FinanceAccountMapper;
import com.yct.livm.web.front.service.IFinanceAccountService;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import java.math.BigDecimal;
import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 14:26
 * @Description:
 */
@Service
public class FinanceAccountServiceImpl extends ServiceImpl<FinanceAccountMapper, FinanceAccount>
        implements IFinanceAccountService {

    // 移除不必要的BeanNameUrlHandlerMapping依赖

    @Override
    public List<FinanceAccount> listByUserId(Long userId) {
        return this.lambdaQuery()
                .eq(FinanceAccount::getUserId, userId)
                .eq(FinanceAccount::getDelFlag, 0)
                .orderByAsc(FinanceAccount::getSort) // 根据自定义顺序排
                .orderByDesc(FinanceAccount::getCreateTime) // 根据创建时间逆序排，最新的排在最前面
                .list();
    }

    @Override
    public Long createAccount(FinanceAccountCreateDTO accountDTO, Long userId) {
        // 1.创建新对象
        FinanceAccount account = new FinanceAccount();

        // 2.复制属性
        BeanUtils.copyProperties(accountDTO, account);

        // 3.设置默认值
        if (accountDTO.getBalance() == null) {
            // 3.1 balance默认值为 0
            account.setBalance(BigDecimal.ZERO);
        }
        if (accountDTO.getSort() == null) {
            // 3.2 排序序号默认为0
            account.setSort(0);
        }

        // 4.设置userId(确保记录是属于创建用户的)
        account.setUserId(userId);

        // 5.保存到数据库
        this.save(account);

        // 6. 返回保存的账户ID
        return account.getId();
    }

    @Override
    public boolean updateAccount(FinanceAccountUpDateDTO accountDTO, Long userId) {
        // 1. 查询账户是否存在且属于该用户
        this.getAccountById(accountDTO.getId(), userId);

        // 2. 创建更新对象
        FinanceAccount account = new FinanceAccount();

        // 3. 复制属性
        BeanUtils.copyProperties(accountDTO, account);

        // 4. 确保用户ID正确，简单来说，就是不允许修改用户ID
        account.setUserId(userId);

        // 5. 执行更新
        boolean success = this.updateById(account);
        // 6. 返回更新结果
        return success;
    }

    @Override
    public boolean deleteAccount(Long accountId, Long userId) {
        // 1. 验证操作账户是否存在并且属于userID
        this.getAccountById(accountId, userId);

        // 2. 逻辑删除
        boolean success = this.removeById(accountId);
        return success;
    }

    @Override
    public FinanceAccount getAccountById(Long accountId, Long userId) {
        FinanceAccount account = this.lambdaQuery()
                .eq(FinanceAccount::getId, accountId)
                .eq(FinanceAccount::getDelFlag, 0)
                .one();
        if (account == null) {
            throw new BusinessException(ResultCode.FINANCE_ACCOUNT_NOT_FOUND);
        }
        if (!account.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FINANCE_ACCOUNT_FORBIDDEN);
        }
        return account;
    }
}
