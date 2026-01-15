package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/15 - 01 - 15 - 16:30
 * @Description:
 */
@Data
public class UpDataRoleDTO {

    @NotNull(message = "角色ID不能为空")
    private Long id;

    @Size(max=50, message = "角色名称长度不能超过50字符")
    private String roleName;

    @Pattern(regexp = "^[A-Z_]+$", message = "角色编码只能包含大写字母和下划线")
    @Size(max = 50, message = "角色编码长度不能超过50个字符")
    private String roleCode;

    @Size(max = 200, message = "描述长度不能超过200个字符")
    private String description;

    private Integer status; // 0-禁用，1-启用
}
