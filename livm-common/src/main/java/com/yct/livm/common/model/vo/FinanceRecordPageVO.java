package com.yct.livm.common.model.vo;

import com.baomidou.mybatisplus.core.metadata.IPage;
import lombok.Data;

import java.math.BigDecimal;

/**
 * @Author: Gx
 * @Date: 2026/3/10 - 03 - 10 - 18:42
 * @Description:
 */
@Data
public class FinanceRecordPageVO<T> {

    // 原生的IPage的核心分页数据
    private IPage<T> pageData;

    // 自定义属性
    private BigDecimal totalAmount;
    private BigDecimal totalIncome;
    private BigDecimal totalSpend;
    private BigDecimal totalBalance;
}
