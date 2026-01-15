package com.yct.livm.web.admin.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.UserDTO;
import com.yct.livm.common.model.pojo.SysUser;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.admin.service.ISysUserService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.apache.ibatis.annotations.Results;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:00
 * @Description: 用户连接管理器
 */
@Validated
@RestController
@RequestMapping("/admin/user")
public class SysUserController {

    @Autowired
    private ISysUserService userService;

    /**
     * 分页查询用户列表
     * @param pageNum 页码
     * @param pageSize 条目数
     * @param username 用户名
     * @param realName 真实名称
     * @param status 启用状态
     * @return 用户列表
     */
    @GetMapping("/list")
    public Result<IPage<SysUser>> list(@RequestParam(defaultValue = "1") Integer pageNum,
                                       @RequestParam(defaultValue = "10") Integer pageSize,
                                       @RequestParam(required = false) String username,
                                       @RequestParam(required = false) String realName,
                                       @RequestParam(required = false) Integer status) {


        IPage<SysUser> sysUserIPage = userService.pageUsers(pageNum, pageSize, username, realName, status);
        return Result.success(sysUserIPage);
    }

    /**
     * 根据ID查询用户
     * @param id 用户id
     * @return
     */
    @GetMapping("/{id}")
    public Result<SysUser> getById(@PathVariable Long id) {

        return Result.success(userService.getUserById(id));
    }

    /**
     * 创建用户
     */
    @PostMapping
    public Result<Long> add(@Valid @RequestBody UserDTO userDTO) {
        Long userId = userService.createUser(userDTO);
        return Result.success(userId);
    }

    /**
     * 更新用户
     */
    @PutMapping
    public Result<Boolean> update(@Valid @RequestBody UserDTO userDTO) {
        if (userDTO.getId() == null) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "用户ID不能为空");
        }
        boolean success = userService.updateUser(userDTO);
        return Result.success(success);
    }

    /**
     * 删除用户（逻辑删除）
     */

    @DeleteMapping("/{id}")
    public Result<Boolean> delete(
            @NotNull(message = "用户ID不能为空")
            @Positive(message = "用户id必须为整数")
            @PathVariable Long id) {
        boolean success = userService.logicDeleteById(id);
        return Result.success(success);
    }

    /**
     * 启用/禁用用户
     */
    @PutMapping("/{id}/status")
    public Result<Boolean> updateStatus(@PathVariable Long id, @RequestParam Integer status) {

        return Result.success(userService.updateUserStatus(id, status));
    }
}
