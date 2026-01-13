package com.yct.livm.web.admin.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.model.pojo.SysUser;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.admin.service.ISysUserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:00
 * @Description:
 */
// livm-web-admin/src/main/java/com/yct/livm/web/admin/controller/SysUserController.java
@RestController
@RequestMapping("/api/admin/user")
public class SysUserController {

    @Autowired
    private ISysUserService userService;

    @GetMapping("/list")
    public Result<IPage<SysUser>> list(@RequestParam(defaultValue = "1") Integer pageNum,
                                       @RequestParam(defaultValue = "10") Integer pageSize,
                                       @RequestParam(required = false) String username) {
        Page<SysUser> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<SysUser> wrapper = new LambdaQueryWrapper<>();
        if (username != null && !username.isEmpty()) {
            wrapper.like(SysUser::getUsername, username);
        }
        wrapper.eq(SysUser::getDelFlag, 0);
        wrapper.orderByDesc(SysUser::getCreateTime);
        return Result.success(userService.page(page, wrapper));
    }

    @GetMapping("/{id}")
    public Result<SysUser> getById(@PathVariable Long id) {
        SysUser user = userService.getById(id);
        if (user == null) {
            return Result.error("用户不存在");
        }
        return Result.success(user);
    }

    @PostMapping
    public Result<Long> add(@RequestBody SysUser user) {
        userService.save(user);
        return Result.success(user.getId());
    }

    @PutMapping
    public Result<Long> update(@RequestBody SysUser user) {
        userService.updateById(user);
        return Result.success(user.getId());
    }

    @DeleteMapping("/{id}")
    public Result<Long> delete(@PathVariable Long id) {
        userService.removeById(id);
        return Result.success(id);
    }
}
