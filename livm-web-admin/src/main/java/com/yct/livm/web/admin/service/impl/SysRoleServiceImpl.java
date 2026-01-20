package com.yct.livm.web.admin.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yct.livm.common.constant.UserConstant;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.RoleDTO;
import com.yct.livm.common.model.dto.UpDataRoleDTO;
import com.yct.livm.common.model.pojo.SysRole;
import com.yct.livm.common.model.pojo.SysUser;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.admin.mapper.SysRoleMapper;
import com.yct.livm.web.admin.mapper.SysRoleMenuMapper;
import com.yct.livm.web.admin.mapper.SysUserRoleMapper;
import com.yct.livm.web.admin.service.ISysRoleService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:01
 * @Description:
 */
@Service
public class SysRoleServiceImpl extends ServiceImpl<SysRoleMapper, SysRole> implements ISysRoleService {

    // 注意：这里需要注入用户角色关联表Mapper（后面再创建）
    // @Autowired
    // private SysUserRoleMapper userRoleMapper;

    @Autowired
    private SysRoleMenuMapper roleMenuMapper;

    @Override
    public Long createRole(RoleDTO roleDTO) {

        // 1. 检查角色编码是否已经存在
        if (this.existsByRoleCode(roleDTO.getRoleCode(), null)) {
            throw new BusinessException(ResultCode.ROLE_ALREADY_EXISTS);
        }

        // 2. 创建角色对象
        SysRole role = new SysRole();
        BeanUtils.copyProperties(roleDTO, role);

        // 3. 设置默认状态
        role.setStatus(UserConstant.DEFAULT_USER_STATUS);

        // 4. 保存状态
        this.save(role);

        // 5. 返回新增角色的ID，mybatis plus会自动映射进去
        return role.getId();
    }

    @Override
    public boolean updateRole(UpDataRoleDTO roleDTO) {

        // 1. 检查角色是否存在
        // SysRole existRole = this.getById(roleDTO.getId());
        // if (existRole == null) {
        //     throw new BusinessException(ResultCode.USER_NOT_FOUND);
        // }
        this.getByRoleId(roleDTO.getId()); // 复用一下检查逻辑

        // 2. 检查角色是否已被其他角色使用
        if (this.existsByRoleCode(roleDTO.getRoleCode(), roleDTO.getId())) {
            throw new BusinessException(ResultCode.ROLE_ALREADY_EXISTS);
        }

        // 3. 复制属性
        SysRole role = new SysRole();
        BeanUtils.copyProperties(roleDTO, role);

        // 4. 更新角色
        return this.updateById(role);
    }

    @Override
    public SysRole getByRoleCode(String roleCode) {

        return lambdaQuery()
                .eq(SysRole::getRoleCode, roleCode)
                .eq(SysRole::getDelFlag, 0)
                .one();
    }

    @Override
    public boolean existsByRoleCode(String roleCode, Long excludeId) {
        return lambdaQuery()
                .eq(SysRole::getRoleCode, roleCode)
                .eq(SysRole::getDelFlag, 0)
                .ne(excludeId != null, SysRole::getId, excludeId)
                .count() > 0;
    }

    @Override
    public boolean isRoleInUse(Long roleId) {
        // TODO: 检查用户角色关联表，判断角色是否被使用
        // 这里需要注入 SysUserRoleMapper
        // return userRoleMapper.countByRoleId(roleId) > 0;
        return false; // 暂时返回false，后续完善
    }

    @Override
    public List<SysRole> getAllEnabledRoles() {
        return lambdaQuery()
                .eq(SysRole::getDelFlag, 0)
                .eq(SysRole::getStatus, 1)
                .list();
    }


    @Override
    public IPage<SysRole> pageRoles(Integer pageNum, Integer pageSize, String roleName, String roleCode, Integer status) {

        Page<SysRole> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<SysRole> wrapper = new LambdaQueryWrapper<>();

        // 条件查询
        if (roleName != null && !roleName.isEmpty()) {
            wrapper.like(SysRole::getRoleName, roleName);
        }
        if (roleCode != null && !roleCode.isEmpty()) {
            wrapper.like(SysRole::getRoleCode, roleCode);
        }
        if (status != null) {
            wrapper.eq(SysRole::getStatus, status);
        }

        // 只查询未删除的记录
        wrapper.eq(SysRole::getDelFlag, 0);
        // 按创建时间倒序
        wrapper.orderByDesc(SysRole::getCreateTime);

        return page(page, wrapper);
    }

    @Override
    public SysRole getByRoleId(Long id) {
        SysRole exitsRole = this.getById(id);
        if (exitsRole == null || exitsRole.getDelFlag() == 1) {
            throw new BusinessException(ResultCode.ROLE_NOT_FOUND);
        }
        return exitsRole;
    }

    @Override
    public boolean logicDeleteById(Long id) {

        // 1. 判断角色是否存在
        this.getByRoleId(id);

        // 2. 检查角色是否被使用
        if (this.isRoleInUse(id)) {
            // 3. 被使用的角色不允许删除
            throw new BusinessException(ResultCode.ROLE_IN_USE);
        }

        return this.removeById(id);
    }

    @Override
    public Boolean updateRoleStatus(Long id, Integer status) {

        // 1. 判断角色是否存在
        this.getByRoleId(id);

        // 2. 创建更新对象
        SysRole upDataRole = new SysRole();
        upDataRole.setId(id);
        upDataRole.setStatus(status);

        // 3. 返回结果
        return this.updateById(upDataRole);
    }

    @Override
    public List<Long> getRoleMenuIds(Long roleId) {
        this.getByRoleId(roleId);
        return roleMenuMapper.selectMenuIdListByRoleId(roleId);
    }

    @Override
    public List<String> getRoleMenuCodes(Long roleId) {
        List<Long> roleMenuIds = this.getRoleMenuIds(roleId);
        return roleMenuMapper.selectMenuCodeByIds(roleMenuIds);
    }
}
