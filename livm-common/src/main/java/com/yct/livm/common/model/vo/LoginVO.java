package com.yct.livm.common.model.vo;

import lombok.Data;

import java.util.List;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:16
 * @Description: 登录响应视图对象
 */
@Data
public class LoginVO {

    private String token; // jwt token

    private Long userId; // 用户ID

    private String userName; // 用户名

    private String realName; // 真实姓名

    private List<String> roles; // 角色编码列表

    private List<String> permissions; // 权限列表（菜单编码）
}
