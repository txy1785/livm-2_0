package com.yct.livm.common.enums;

import lombok.Getter;

/**
 * @Author: Gx
 * @Date: 2026/2/2 - 02 - 02 - 17:52
 * @Description: 文件枚举类型
 */
@Getter
public enum FileType {
    /**
     * 图片
     */
    IMAGE("IMAGE", "图片"),

    /**
     * 文档
     */
    DOCUMENT("DOCUMENT", "文档"),

    /**
     * 其他
     */
    OTHER("OTHER", "其他");

    private final String code;
    private final String desc;

    FileType(String code, String desc) {
        this.code = code;
        this.desc = desc;
    }

    /**
     * 根据MIME类型判断文件类型
     */
    public static FileType fromMimeType(String mimeType) {
        if (mimeType == null) {
            return OTHER;
        }
        if (mimeType.startsWith("image/")) {
            return IMAGE;
        }
        if (mimeType.startsWith("application/pdf") ||
                mimeType.startsWith("application/msword") ||
                mimeType.startsWith("application/vnd.openxmlformats-officedocument")) {
            return DOCUMENT;
        }
        return OTHER;
    }
}
