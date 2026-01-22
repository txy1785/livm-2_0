package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 9:56
 * @Description:
 */
@Data
@TableName("sys_note")
public class SysNote extends BaseEntity {

    @TableField("user_id")
    private Long userId;

    @TableField("folder_id")
    private Long folderId;

    @TableField("title")
    private String title;

    @TableField("content")
    private String content;

}
