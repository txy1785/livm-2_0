package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.FinanceAccountCreateDTO;
import com.yct.livm.common.model.dto.FinanceAccountUpDateDTO;
import com.yct.livm.common.model.dto.FinanceRecordCreateDTO;
import com.yct.livm.common.model.dto.TransferDTO;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.mapper.FinanceAccountMapper;
import com.yct.livm.web.front.service.IFinanceAccountService;
import com.yct.livm.web.front.service.IFinanceRecordService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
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

    @Autowired
    private IFinanceRecordService recordService;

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
    @Transactional(rollbackFor = Exception.class)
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

        // 4.1 如果是该用户创建的第一个账户，则自动设为默认账户
        Long existingCount = this.lambdaQuery()
                .eq(FinanceAccount::getUserId, userId)
                .eq(FinanceAccount::getDelFlag, 0)
                .count();
        account.setIsDefault(existingCount != null && existingCount == 0 ? 1 : 0);

        // 5.保存到数据库
        this.save(account);

        // 6. 返回保存的账户ID
        return account.getId();
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean updateAccount(FinanceAccountUpDateDTO accountDTO, Long userId) {
        // 1. 查询账户是否存在且属于该用户
        FinanceAccount dbAccount = this.getAccountById(accountDTO.getId(), userId);

        // 2. 创建更新对象
        FinanceAccount account = new FinanceAccount();

        // 3. 复制属性
        BeanUtils.copyProperties(accountDTO, account);

        // 4. 确保用户ID正确，简单来说，就是不允许修改用户ID
        account.setUserId(userId);

        // 4.1 默认账户切换逻辑：
        // - 同一用户只能有一个默认账户
        // - 当将某个账户设置为默认（isDefault == 1）时，自动把其他账户的默认标记清零
        if (accountDTO.getIsDefault() != null && accountDTO.getIsDefault() == 1) {
            this.lambdaUpdate()
                    .eq(FinanceAccount::getUserId, userId)
                    .eq(FinanceAccount::getDelFlag, 0)
                    .ne(FinanceAccount::getId, dbAccount.getId())
                    .set(FinanceAccount::getIsDefault, 0)
                    .update();
            account.setIsDefault(1);
        }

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

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean transfer(TransferDTO dto, Long userId) {
        // 1. 验证转出账户
        FinanceAccount fromAccount = getAccountById(dto.getFromAccountId(), userId);
        
        // 2. 验证转入账户
        FinanceAccount toAccount = getAccountById(dto.getToAccountId(), userId);
        
        // 3. 验证不能是同一个账户
        if (fromAccount.getId().equals(toAccount.getId())) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "转出账户和转入账户不能相同");
        }
        
        // 4. 验证余额是否充足
        BigDecimal amount = BigDecimal.valueOf(dto.getAmount());
        if (fromAccount.getBalance().compareTo(amount) < 0) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "转出账户余额不足");
        }
        
        // 5. 更新账户余额
        fromAccount.setBalance(fromAccount.getBalance().subtract(amount));
        toAccount.setBalance(toAccount.getBalance().add(amount));
        this.updateById(fromAccount);
        this.updateById(toAccount);
        
        // 6. 创建转账记录（两条：一条支出，一条收入）
        // 注意：转账记录不设置categoryId，使用null表示转账类型
        
        // 6.1 转出账户记录（支出）
        FinanceRecordCreateDTO outRecord = new FinanceRecordCreateDTO();
        outRecord.setAccountId(fromAccount.getId());
        outRecord.setCategoryId(null); // 转账不设置分类
        outRecord.setRecordType(2); // 支出
        outRecord.setAmount(BigDecimal.valueOf(dto.getAmount()));
        outRecord.setRecordDate(java.time.LocalDate.parse(dto.getTransferDate()));
        outRecord.setRemark("转账至 " + toAccount.getAccountName() + (dto.getRemark() != null && !dto.getRemark().isEmpty() ? "：" + dto.getRemark() : ""));
        recordService.createRecord(outRecord, userId);
        
        // 6.2 转入账户记录（收入）
        FinanceRecordCreateDTO inRecord = new FinanceRecordCreateDTO();
        inRecord.setAccountId(toAccount.getId());
        inRecord.setCategoryId(null); // 转账不设置分类
        inRecord.setRecordType(1); // 收入
        inRecord.setAmount(BigDecimal.valueOf(dto.getAmount()));
        inRecord.setRecordDate(java.time.LocalDate.parse(dto.getTransferDate()));
        inRecord.setRemark("从 " + fromAccount.getAccountName() + " 转入" + (dto.getRemark() != null && !dto.getRemark().isEmpty() ? "：" + dto.getRemark() : ""));
        recordService.createRecord(inRecord, userId);
        
        return true;
    }


}
