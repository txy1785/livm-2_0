package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.FinanceRecordCreateDTO;
import com.yct.livm.common.model.dto.FinanceRecordUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.common.model.pojo.FinanceRecord;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.mapper.FinanceAccountMapper;
import com.yct.livm.web.front.mapper.FinanceRecordMapper;
import com.yct.livm.web.front.service.IFinanceRecordService;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Objects;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 17:02
 * @Description:
 */
@Service
public class FinanceRecordServiceImpl extends ServiceImpl<FinanceRecordMapper, FinanceRecord>
        implements IFinanceRecordService {

    private final FinanceAccountMapper accountMapper;

    public FinanceRecordServiceImpl(FinanceAccountMapper accountMapper) {
        this.accountMapper = accountMapper;
    }

    /**
     * 校验账户是否存在、未删除且属于指定用户
     */
    private FinanceAccount validateAndGetAccount(Long accountId, Long userId) {
        FinanceAccount account = accountMapper.selectById(accountId);
        if (account == null || account.getDelFlag() != null && account.getDelFlag() != 0) {
            throw new BusinessException(ResultCode.FINANCE_ACCOUNT_NOT_FOUND);
        }
        if (!account.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FINANCE_ACCOUNT_FORBIDDEN);
        }
        return account;
    }
    @Override
    public IPage<FinanceRecord> pageRecords(
            Page<FinanceRecord> page,
            Long userId, Long accountId,
            Long categoryId,
            Integer recordType,
            LocalDate startDate,
            LocalDate endDate) {

        LambdaQueryWrapper<FinanceRecord> wrapper = new LambdaQueryWrapper<>();

        // 绑定查询用户ID
        wrapper.eq(FinanceRecord::getUserId, userId);
        // 查询未删除的记录
        wrapper.eq(FinanceRecord::getDelFlag, 0);

        // 1. 动态构建查询条件
        if (accountId != null) {
            wrapper.eq(FinanceRecord::getAccountId, accountId);
        }
        if (categoryId != null) {
            wrapper.eq(FinanceRecord::getCategoryId, categoryId);
        }
        if (recordType != null) {
            wrapper.eq(FinanceRecord::getRecordType, recordType);
        }
        if (startDate != null) {
            wrapper.ge(FinanceRecord::getRecordDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(FinanceRecord::getRecordDate, endDate);
        }

        // 2. 排序
        // 2.1 按日期倒序(最新的在前)
        wrapper.orderByDesc(FinanceRecord::getRecordDate);
        wrapper.orderByAsc(FinanceRecord::getCreateTime);

        // 3. 执行查询
        return this.page(page, wrapper);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Long createRecord(FinanceRecordCreateDTO recordCreateDTO, Long userId) {
        // 1) 校验账户归属
        FinanceAccount account = validateAndGetAccount(recordCreateDTO.getAccountId(), userId);

        // 2) 非转账记录：创建账单时同步更新账户余额
        // 说明：转账记录由 transfer() 先行更新账户余额，这里避免重复增减。
        // 约定：转账记录 categoryId 为空。
        if (recordCreateDTO.getCategoryId() != null) {
            BigDecimal amount = recordCreateDTO.getAmount();
            if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
                throw new BusinessException(ResultCode.BAD_REQUEST, "金额必须大于0");
            }

            Integer recordType = recordCreateDTO.getRecordType();
            if (Objects.equals(recordType, 1)) {
                // 收入：余额增加
                account.setBalance(account.getBalance().add(amount));
            } else if (Objects.equals(recordType, 2)) {
                // 支出：余额扣减（不足则拒绝）
                if (account.getBalance().compareTo(amount) < 0) {
                    throw new BusinessException(ResultCode.BAD_REQUEST, "账户余额不足");
                }
                account.setBalance(account.getBalance().subtract(amount));
            } else {
                throw new BusinessException(ResultCode.BAD_REQUEST, "记录类型不合法");
            }
            accountMapper.updateById(account);
        }

        FinanceRecord record = new FinanceRecord();
        // 复制属性
        BeanUtils.copyProperties(recordCreateDTO, record);
        // 绑定用户ID
        record.setUserId(userId);
        // 设置默认值
        // TODO 可以添加账户和分类的校验逻辑

        this.save(record);
        return record.getId();
    }

    @Override
    public boolean updateRecord(FinanceRecordUpDateDTO recordUpDateDTO, Long userId) {

        // 验证
        this.getRecordById(recordUpDateDTO.getId(), userId);

        // 创建对象
        FinanceRecord record = new FinanceRecord();
        BeanUtils.copyProperties(recordUpDateDTO, record);

        // 不允许修改userId
        record.setUserId(userId);

        // 执行更新
        boolean success = this.updateById(record);

        return success;
    }

    @Override
    public boolean deleteRecord(Long recordId, Long userId) {
        this.getRecordById(recordId, userId);
        boolean success = this.removeById(recordId);
        return success;
    }

    @Override
    public BigDecimal sumAmount(Long userId, Integer recordType, LocalDate startDate, LocalDate endDate) {

        LambdaQueryWrapper<FinanceRecord> wrapper = new LambdaQueryWrapper<>();

        wrapper.eq(FinanceRecord::getUserId, userId)
                .eq(FinanceRecord::getRecordType, recordType)
                .eq(FinanceRecord::getDelFlag, 0);

        if (startDate != null) {
            wrapper.ge(FinanceRecord::getRecordDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(FinanceRecord::getRecordDate, endDate);
        }

        List<FinanceRecord> records = this.list(wrapper);
        BigDecimal reduce = records.stream()
                .map(FinanceRecord::getAmount) // 提取每条记录的amount字段（金额）
                .reduce(BigDecimal.ZERO, BigDecimal::add); // 累加所有金额。初始值为0
        return reduce;
    }

    @Override
    public Map<Long, BigDecimal> sumAmountByCategory(
            Long userId, Integer recordType, LocalDate startDate, LocalDate endDate) {

        LambdaQueryWrapper<FinanceRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(FinanceRecord::getUserId, userId)
                .eq(FinanceRecord::getRecordType, recordType)
                .eq(FinanceRecord::getDelFlag, 0)
                // 说明：转账等特殊记录的 categoryId 允许为 null，这里做分类汇总时直接过滤掉，以免 groupingBy 产生 null key
                .isNotNull(FinanceRecord::getCategoryId);
        if (startDate != null) {
            wrapper.ge(FinanceRecord::getRecordDate, startDate);
        }
        if (endDate != null) {
            wrapper.le(FinanceRecord::getRecordDate, endDate);
        }
        List<FinanceRecord> records = this.list(wrapper);

        Map<Long, BigDecimal> collect = records.stream()
                .collect(Collectors.groupingBy(
                        // 第一个参数：分组依据 → 按categoryId（分类ID）分组
                        FinanceRecord::getCategoryId,
                        // 第二个参数：分组后对每组的处理 → 累加该组的amount字段
                        Collectors.reducing(
                                BigDecimal.ZERO,       // 累加初始值（避免空组返回null）
                                FinanceRecord::getAmount, // 要累加的字段（每条记录的金额）
                                BigDecimal::add        // 累加规则（BigDecimal的add方法）
                        )
                ));
        return collect;
    }

    @Override
    public FinanceRecord getRecordById(Long recordId, Long userId) {
        FinanceRecord record = this.lambdaQuery()
                .eq(FinanceRecord::getId, recordId)
                .eq(FinanceRecord::getDelFlag, 0)
                .one();
        if (record == null) {
            throw new BusinessException(ResultCode.FINANCE_RECORD_NOT_FOUND);
        }
        if (!record.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.FINANCE_RECORD_FORBIDDEN);
        }
        return record;
    }

    @Override
    public List<FinanceRecord> getRecordByRecordType(Integer recordType, Long userId) {
        //1. 检查用户是否登录
        Long userIdSSS = SecurityUtils.getCurrentUserId();
        System.out.println("================================AI调用了查询账单的方法。。。");
        return this.lambdaQuery()
                .eq(FinanceRecord::getUserId, userId)
                .eq(FinanceRecord::getDelFlag, 0)
                .eq(FinanceRecord::getRecordType, recordType)
                .orderByDesc(FinanceRecord::getRecordDate)
                .list();

    }
}
