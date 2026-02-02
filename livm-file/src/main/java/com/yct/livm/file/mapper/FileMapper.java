package com.yct.livm.file.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.SysFile;
import org.apache.ibatis.annotations.Mapper;

/**
 * @Author: Gx
 * @Date: 2026/2/2 - 02 - 02 - 18:17
 * @Description: 文件Mapper接口
 */
@Mapper
public interface FileMapper extends BaseMapper<SysFile> {
}
