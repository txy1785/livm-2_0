package com.yct.livm.common.model.vo;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/23 - 01 - 23 - 16:45
 * @Description: 最近笔记视图对象
 */
@Data
public class RecentNoteVO {

    private Long id;
    private String title;
    private Long folderId;
    private String folderName; // 所属文件夹名称
    private LocalDateTime updateTime;
}
