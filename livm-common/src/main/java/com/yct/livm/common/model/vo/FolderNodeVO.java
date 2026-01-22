package com.yct.livm.common.model.vo;

import lombok.Data;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 10:13
 * @Description:
 */
@Data
public class FolderNodeVO {

    private Long id;
    private Long parentId;
    private String name;
    private Integer sort;
    private Boolean leaf; // 前端根据是否还有子节点判定（可选）
}
