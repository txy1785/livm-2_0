package com.yct.livm.common.model.dto;

import lombok.Data;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.RequestParam;

import java.time.LocalDate;

/**
 * @Author: Gx
 * @Date: 2026/1/30 - 01 - 30 - 11:16
 * @Description:
 */
@Data
public class FinanceRecordQueryDTO {
    private Long accountId;
    private Long categoryId;
    private Integer recordType;
    private LocalDate startDate;
    private LocalDate endDate;
}
