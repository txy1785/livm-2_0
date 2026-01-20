package com.yct.livm.common.model.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:15
 * @Description: 登录数据传输对象
 */
@Data
public class LoginDTO {

    @NotBlank(message = "用户名不能为空")
    private String username;

    @NotBlank(message = "密码不能为空")
    private String password;
}
