package com.yct.livm.web.front.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.model.pojo.HealthExerciseType;
import com.yct.livm.web.front.mapper.HealthExerciseTypeMapper;
import com.yct.livm.web.front.service.IHealthExerciseTypeService;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 运动类型Service实现类
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 15:09
 * @Description:
 */
@Service
public class HealthExerciseTypeServiceImpl
        extends ServiceImpl<HealthExerciseTypeMapper, HealthExerciseType>
        implements IHealthExerciseTypeService {

    @Override
    public List<HealthExerciseType> listAllTypes() {
        LambdaQueryWrapper<HealthExerciseType> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(HealthExerciseType::getDelFlag, 0)
                .orderByAsc(HealthExerciseType::getSort)
                .orderByDesc(HealthExerciseType::getCreateTime);
        return this.list(wrapper);
    }
}
