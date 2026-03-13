package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.dto.FinanceRecordCreateDTO;
import com.yct.livm.common.model.dto.FinanceRecordUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceAccount;
import com.yct.livm.common.model.pojo.FinanceRecord;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * @Author: Gx
 * @Date: 2026/1/26 - 01 - 26 - 17:00
 * @Description: 财务记录Service接口
 */
public interface IFinanceRecordService extends IService<FinanceRecord> {

    /**
     * 分页查询记录
     *
     * @param page 分页对象
     * @param userId 用户ID
     * @param accountId 账户ID（可选）
     * @param categoryId 分类ID（可选）
     * @param recordType 记录类型（可选）
     * @param startDate 开始日期（可选）
     * @param endDate 结束日期（可选）
     * @return 分页结果
     */
    IPage<FinanceRecord> pageRecords(
            Page<FinanceRecord> page,
            Long userId,
            Long accountId,
            Long categoryId,
            Integer recordType,
            LocalDate startDate,
            LocalDate endDate
    );

    /**
     * 创建记录
     *
     * @param recordCreateDTO 记录信息
     * @param userId 用户ID
     * @return 记录ID
     */
    Long createRecord(FinanceRecordCreateDTO recordCreateDTO, Long userId);

    /**
     * 更新记录
     *
     * @param recordUpDateDTO 记录信息
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean updateRecord(FinanceRecordUpDateDTO recordUpDateDTO, Long userId);

    /**
     * 删除记录（逻辑删除）
     *
     * @param recordId 记录ID
     * @param userId 用户ID
     * @return 是否成功
     */
    boolean deleteRecord(Long recordId, Long userId);

    /**
     * 统计指定日期范围内的总金额
     *
     * @param userId 用户ID
     * @param recordType 记录类型：1-收入，2-支出
     * @param startDate 开始日期
     * @param endDate 结束日期
     * @return 总金额
     */
    BigDecimal sumAmount(Long userId, Integer recordType, LocalDate startDate, LocalDate endDate);

    /**
     * 按分类统计金额
     *
     * @param userId 用户ID
     * @param recordType 记录类型
     * @param startDate 开始日期
     * @param endDate 结束日期
     * @return Map<分类ID, 金额>
     */
    Map<Long, BigDecimal> sumAmountByCategory(
            Long userId,
            Integer recordType,
            LocalDate startDate,
            LocalDate endDate
    );

    /**
     * 根据记录ID获取财务记录
     * @param recordId 财务记录ID
     * @param userId 用户ID
     * @return 财务记录对象
     */
    FinanceRecord getRecordById(Long recordId, Long userId);

    /**
     * 按照类型查询账单
     * @param recordType
     * @return
     */
    List<FinanceRecord> getRecordByRecordType(Integer recordType, Long userId);
}
