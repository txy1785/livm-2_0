package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 9:54
 * @Description:
 */
@Data
@TableName("sys_folder")
public class SysFolder extends BaseEntity {

    @TableField("user_id")
    private Long userId;

    @TableField("parent_id")
    private Long parentId;

    @TableField("name")
    private String name;

    @TableField("sort")
    private Integer sort;

}
