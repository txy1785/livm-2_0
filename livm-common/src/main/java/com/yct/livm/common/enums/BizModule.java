package com.yct.livm.common.enums;

import lombok.Data;

/**
 * 业务模块枚举
 * 用于区分文件的不同业务来源
 */
public enum BizModule {

    /**
     * 个人资产库（独立上传的文件）
     */
    ASSET_LIB("ASSET_LIB", "个人资产库"),

    /**
     * 知识库笔记附件
     */
    KB_NOTE("KB_NOTE", "知识库笔记"),

    /**
     * 任务附件
     */
    TASK("TASK", "任务"),

    /**
     * 财务模块文件（票据、凭证等）
     */
    FINANCE("FINANCE", "财务"),

    /**
     * 大模型知识库文件（供AI学习的文档）
     */
    AI_KNOWLEDGE("AI_KNOWLEDGE", "大模型知识库"),

    /**
     * 其他业务模块（预留）
     */
    OTHER("OTHER", "其他");

    private final String code;
    private final String desc;

    BizModule(String code, String desc) {
        this.code = code;
        this.desc = desc;
    }

    public String getCode() {
        return code;
    }

    public String getDesc() {
        return desc;
    }

    /**
     * 根据 code 获取枚举
     * @param code
     * @return
     */
    public static BizModule fromCode(String code) {
        for (BizModule module : BizModule.values()) {
            if (module.code.equals(code)) {
                return module;
            }
        }
        return OTHER;
    }

}
