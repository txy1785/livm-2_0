package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:56
 * @Description:
 */
@Data
@TableName("sys_user")
public class SysUser extends BaseEntity{

    @TableField("username")
    private String username;

    @TableField("password")
    private String password;

    /**
     * 真实姓名
     */
    @TableField("real_name")
    private String realName;

    @TableField("email")
    private String email;

    @TableField("phone")
    private String phone;

    @TableField("avatar")
    private String avatar;

    /**
     * 状态：0-禁用， 1-启用
     */
    @TableField("status")
    private Integer status;


}