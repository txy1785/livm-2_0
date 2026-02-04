package com.yct.livm.web.front.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yct.livm.common.model.pojo.HealthExerciseType;

import java.util.List;

/**
 * 运动类型Service接口
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 15:08
 * @Description:
 */
public interface IHealthExerciseTypeService extends IService<HealthExerciseType> {

    /**
     * 获取所有运动类型列表
     *
     * 为什么不需要 user_id？
     * - 运动类型是系统级的，所有用户共享
     * - 不需要按用户筛选
     *
     * @return 运动类型列表
     */
    List<HealthExerciseType> listAllTypes();
}
