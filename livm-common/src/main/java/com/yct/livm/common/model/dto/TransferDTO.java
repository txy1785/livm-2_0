package com.yct.livm.common.model.dto;

import lombok.Data;

/**
 * 转账DTO
 */
@Data
public  class TransferDTO {
    private Long fromAccountId;
    private Long toAccountId;
    private Double amount;
    private String transferDate;
    private String remark;
}
