package com.yct.livm.web.front.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.OperationLog;
import org.apache.ibatis.annotations.Mapper;

/**
 * 操作日志Mapper
 *
 * @Author: Gx
 * @Date: 2026/2/8
 */
@Mapper
public interface OperationLogMapper extends BaseMapper<OperationLog> {
}
