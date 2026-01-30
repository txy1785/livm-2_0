package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.dto.FinanceRecordCreateDTO;
import com.yct.livm.common.model.dto.FinanceRecordQueryDTO;
import com.yct.livm.common.model.dto.FinanceRecordUpDateDTO;
import com.yct.livm.common.model.pojo.FinanceRecord;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.common.utils.SecurityUtils;
import com.yct.livm.web.front.service.IFinanceRecordService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.apache.logging.log4j.message.Message;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Map;

/**
 * @Author: Gx
 * @Date: 2026/1/27 - 01 - 27 - 11:27
 * @Description: 财务记录Controller
 */
@RestController
@RequestMapping("/front/finance/records")
public class FinanceRecordController {

    @Autowired
    private IFinanceRecordService recordService;

    /**
     * 分页查询记录
     * <p>
     * 使用 POST
     * - 避免 URL 过长
     * - 更灵活的参数传递
     */
    @PostMapping("/page")
    // public Result<IPage<FinanceRecord>> pageRecords(
    //         @RequestParam(defaultValue = "1") Integer pageNum,
    //         @RequestParam(defaultValue = "10") Integer pageSize,
    //         @RequestParam(required = false) Long accountId,
    //         @RequestParam(required = false) Long categoryId,
    //         @RequestParam(required = false) Integer recordType,
    //         @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
    //         @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    // ) {
    public Result<IPage<FinanceRecord>> pageRecords(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestBody(required = false) FinanceRecordQueryDTO financeRecordQueryDTO
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Page<FinanceRecord> page = new Page<>(pageNum, pageSize);
        IPage<FinanceRecord> result = recordService.pageRecords(
                page, userId, financeRecordQueryDTO.getAccountId(),
                financeRecordQueryDTO.getCategoryId(),
                financeRecordQueryDTO.getRecordType(),
                financeRecordQueryDTO.getStartDate(),
                financeRecordQueryDTO.getEndDate()
        );

        return Result.success(result);
    }

    /**
     * 获取记录详情
     */
    @GetMapping("/{id}")
    public Result<FinanceRecord> getRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();

        FinanceRecord record = recordService.getRecordById(id, userId);

        return Result.success(record);
    }

    /**
     * 创建记录
     */
    @PostMapping
    public Result<Long> createRecord(@Valid @RequestBody FinanceRecordCreateDTO dto) {
        Long userId = SecurityUtils.requireCurrentUserId();

        Long recordId = recordService.createRecord(dto, userId);
        return Result.success(recordId);
    }

    /**
     * 更新记录
     */
    @PutMapping("/{id}")
    public Result<Boolean> updateRecord(
            @PathVariable @NotNull(message = "记录ID不能为空") Long id,
            @Valid @RequestBody FinanceRecordUpDateDTO dto
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();

        dto.setId(id);

        boolean success = recordService.updateRecord(dto, userId);
        return Result.success(success);
    }

    /**
     * 删除记录
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> deleteRecord(@PathVariable Long id) {
        Long userId = SecurityUtils.requireCurrentUserId();
        boolean success = recordService.deleteRecord(id, userId);
        return Result.success(success);
    }

    /**
     * 统计总金额
     * <p>
     * 为什么单独提供一个统计接口？
     * - 统计是常用操作，单独接口更清晰
     * - 可以缓存统计结果，提高性能
     */
    @GetMapping("/sum")
    public Result<BigDecimal> sumAmount(
            @RequestParam Integer recordType,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        BigDecimal sum = recordService.sumAmount(userId, recordType, startDate, endDate);
        return Result.success(sum);
    }

    /**
     * 按分类统计金额
     * <p>
     * 为什么返回 Map？
     * - Map<分类ID, 金额> 便于前端展示
     * - 前端可以根据分类ID查询分类名称
     */
    @GetMapping("/sum-by-category")
    public Result<Map<Long, BigDecimal>> sumAmountByCategory(
            @RequestParam Integer recordType,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate
    ) {
        Long userId = SecurityUtils.requireCurrentUserId();
        Map<Long, BigDecimal> result = recordService.sumAmountByCategory(
                userId, recordType, startDate, endDate
        );
        return Result.success(result);
    }
}
