package com.yct.livm.web.admin.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.MenuDTO;
import com.yct.livm.common.model.dto.UpDataMenuDTO;
import com.yct.livm.common.model.pojo.SysMenu;
import com.yct.livm.common.model.vo.MenuVO;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.admin.service.ISysMenuService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:00
 * @Description: 菜单管理控制器
 */
@RestController
@RequestMapping("/admin/menu")
public class SysMenuController {

    @Autowired
    private ISysMenuService menuService;

    /**
     * 分页查询菜单列表
     */
    @GetMapping("/list")
    public Result<IPage<SysMenu>> list(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize,
            @RequestParam(required = false) String menuName,
            @RequestParam(required = false) Integer menuType,
            @RequestParam(required = false) Integer status) {

        return Result.success(menuService.pageMenus(pageNum, pageSize, menuName, menuType, status));


    }

    /**
     * 获取菜单树形结构
     */
    @GetMapping("/tree")
    public Result<List<MenuVO>> getMenuTree() {
        List<MenuVO> menuTree = menuService.buildMenuTree();
        return Result.success(menuTree);
    }

    /**
     * 根据父菜单ID获取子树
     */
    @GetMapping("/tree/{parentId}")
    public Result<List<MenuVO>> getMenuTreeByParentId(@PathVariable Long parentId) {
        List<MenuVO> menuTree = menuService.buildMenuTreeByParentId(parentId);
        return Result.success(menuTree);
    }

    /**
     * 根据ID查询菜单
     */
    @GetMapping("/{id}")
    public Result<SysMenu> getById(@PathVariable Long id) {

        return Result.success(menuService.getByMenuId(id));
    }

    /**
     * 创建菜单
     */
    @PostMapping
    public Result<Long> create(@Valid @RequestBody MenuDTO menuDTO) {
        Long menuId = menuService.createMenu(menuDTO);
        return Result.success(menuId);
    }

    /**
     * 更新菜单
     */
    @PutMapping
    public Result<Boolean> update(@Valid @RequestBody UpDataMenuDTO upDataMenuDTO) {
        // 已经使用@Valid做参数校验了，这里不需要重复
        boolean success = menuService.updateMenu(upDataMenuDTO);
        return Result.success(success);
    }

    /**
     * 删除菜单（逻辑删除）
     */
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {

        return Result.success(menuService.logicDeleteById(id));
    }

    /**
     * 启用/禁用菜单
     */
    @PutMapping("/{id}/status")
    public Result<Boolean> updateStatus(@PathVariable Long id, @RequestParam Integer status) {

        return Result.success(menuService.updateMenuStatus(id, status));
    }
}
