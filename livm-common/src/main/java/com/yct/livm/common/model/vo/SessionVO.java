package com.yct.livm.common.model.vo;

import lombok.Data;

/**
 * 会话信息 VO
 */
@Data
public class SessionVO {
    private String sessionId;
    private String deviceType;
    private String browser;
    private String os;
    private Long loginTime;
    private Long lastAccessTime;
    private String ip;
    private String location;
    private Boolean isCurrent;
}

