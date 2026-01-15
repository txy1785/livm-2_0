package com.yct.livm.web.admin.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.RoleDTO;
import com.yct.livm.common.model.dto.UpDataRoleDTO;
import com.yct.livm.common.model.pojo.SysRole;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.admin.service.ISysRoleService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:00
 * @Description: 角色管理器
 */
@RestController
@RequestMapping("admin/role")
public class SysRoleController {
    @Autowired
    private ISysRoleService roleService;

    /**
     * 分页查询角色列表
     */
    @GetMapping("/list")
    public Result<IPage<SysRole>> list(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String roleName,
            @RequestParam(required = false) String roleCode,
            @RequestParam(required = false) Integer status) {

        return Result.success(roleService.pageRoles(pageNum, pageSize, roleName, roleCode, status));
    }

    /**
     * 获取所有启用的角色列表（用于下拉选择）
     */
    @GetMapping("/enabled")
    public Result<List<SysRole>> getAllEnabled() {
        List<SysRole> roles = roleService.getAllEnabledRoles();
        return Result.success(roles);
    }

    /**
     * 根据ID查询角色
     */
    @GetMapping("/{id}")
    public Result<SysRole> getById(@PathVariable Long id) {
        return Result.success(roleService.getByRoleId(id));
    }

    /**
     * 创建角色
     */
    @PostMapping
    public Result<Long> create(@Valid @RequestBody RoleDTO roleDTO) {
        Long roleId = roleService.createRole(roleDTO);
        return Result.success(roleId);
    }

    /**
     * 更新角色
     */
    @PutMapping
    public Result<Boolean> update(@Valid @RequestBody UpDataRoleDTO roleDTO) {
        if (roleDTO.getId() == null) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "角色ID不能为空");
        }
        boolean success = roleService.updateRole(roleDTO);
        return Result.success(success);
    }

    /**
     * 删除角色（逻辑删除）
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {

        boolean success = roleService.logicDeleteById(id);
        return Result.success(success);
    }

    /**
     * 启用/禁用角色
     */
    @PutMapping("/{id}/status")
    public Result<Boolean> updateStatus(@PathVariable Long id, @RequestParam Integer status) {

        return Result.success(roleService.updateUserStatus(id, status));
    }
}
