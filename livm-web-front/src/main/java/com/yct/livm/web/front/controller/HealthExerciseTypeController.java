package com.yct.livm.web.front.controller;

import com.yct.livm.common.model.pojo.HealthExerciseType;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.front.service.IHealthExerciseTypeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * 运动类型Controller
 *
 * @Author: Gx
 * @Date: 2026/2/4 - 02 - 04 - 16:00
 * @Description:
 */
@RestController
@RequestMapping("/front/health/exercise-types")
public class HealthExerciseTypeController {

    // 健康记录，后续又需要就启用


    @Autowired
    private IHealthExerciseTypeService exerciseTypeService;

    /**
     * 获取所有运动类型列表
     *
     * 为什么不需要 user_id？
     * - 运动类型是系统级的，所有用户共享
     * - 不需要权限校验
     */
    @GetMapping
    public Result<List<HealthExerciseType>> listExerciseTypes() {
        List<HealthExerciseType> types = exerciseTypeService.listAllTypes();
        return Result.success(types);
    }
}
