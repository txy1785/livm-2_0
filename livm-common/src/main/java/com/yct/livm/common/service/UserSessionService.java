package com.yct.livm.common.service;

import lombok.Data;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.concurrent.TimeUnit;

/**
 * 用户会话服务（Redis）
 *
 * Key 设计：
 * - 用户会话 Hash： livm:session:user:{userId}  field=sessionId value=SessionInfo
 * - token -> sessionId 映射： livm:session:token:{tokenHash} value=sessionId
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class UserSessionService {

    private static final String SESSION_PREFIX = "livm:session:user:";
    private static final String TOKEN_SESSION_PREFIX = "livm:session:token:";

    private final RedisTemplate<String, Object> redisTemplate;

    public void createSession(Long userId, String sessionId, SessionInfo sessionInfo, long ttlSeconds) {
        if (userId == null || sessionId == null || sessionId.isBlank()) {
            return;
        }
        try {
            String key = SESSION_PREFIX + userId;
            redisTemplate.opsForHash().put(key, sessionId, sessionInfo);
            if (ttlSeconds > 0) {
                redisTemplate.expire(key, ttlSeconds, TimeUnit.SECONDS);
                if (sessionInfo != null && sessionInfo.getTokenHash() != null && !sessionInfo.getTokenHash().isBlank()) {
                    redisTemplate.opsForValue().set(
                            TOKEN_SESSION_PREFIX + sessionInfo.getTokenHash(),
                            sessionId,
                            ttlSeconds,
                            TimeUnit.SECONDS
                    );
                }
            }
            log.info("Session created: userId={}, sessionId={}", userId, sessionId);
        } catch (Exception e) {
            log.error("Failed to create session: userId={}, sessionId={}", userId, sessionId, e);
        }
    }

    @SuppressWarnings("unchecked")
    public List<SessionInfo> getSessions(Long userId) {
        if (userId == null) {
            return Collections.emptyList();
        }
        try {
            String key = SESSION_PREFIX + userId;
            Map<Object, Object> entries = redisTemplate.opsForHash().entries(key);
            if (entries == null || entries.isEmpty()) {
                return Collections.emptyList();
            }

            List<SessionInfo> sessions = new ArrayList<>();
            for (Map.Entry<Object, Object> entry : entries.entrySet()) {
                Object v = entry.getValue();
                if (v instanceof SessionInfo) {
                    sessions.add((SessionInfo) v);
                }
            }

            // 默认按最近访问时间倒序
            sessions.sort((a, b) -> Long.compare(
                    b.getLastAccessTime() == null ? 0L : b.getLastAccessTime(),
                    a.getLastAccessTime() == null ? 0L : a.getLastAccessTime()
            ));
            return sessions;
        } catch (Exception e) {
            log.error("Failed to get sessions: userId={}", userId, e);
            return Collections.emptyList();
        }
    }

    public void removeSession(Long userId, String sessionId) {
        if (userId == null || sessionId == null || sessionId.isBlank()) {
            return;
        }
        try {
            String key = SESSION_PREFIX + userId;
            // 先取出 tokenHash，用于清理映射
            Object v = redisTemplate.opsForHash().get(key, sessionId);
            if (v instanceof SessionInfo) {
                String tokenHash = ((SessionInfo) v).getTokenHash();
                if (tokenHash != null && !tokenHash.isBlank()) {
                    redisTemplate.delete(TOKEN_SESSION_PREFIX + tokenHash);
                }
            }
            redisTemplate.opsForHash().delete(key, sessionId);
            log.info("Session removed: userId={}, sessionId={}", userId, sessionId);
        } catch (Exception e) {
            log.error("Failed to remove session: userId={}, sessionId={}", userId, sessionId, e);
        }
    }

    public void removeSessionByTokenHash(Long userId, String tokenHash) {
        if (userId == null || tokenHash == null || tokenHash.isBlank()) {
            return;
        }
        try {
            Object sessionIdObj = redisTemplate.opsForValue().get(TOKEN_SESSION_PREFIX + tokenHash);
            if (sessionIdObj != null) {
                removeSession(userId, sessionIdObj.toString());
            }
        } catch (Exception e) {
            log.error("Failed to remove session by tokenHash: userId={}", userId, e);
        }
    }

    @Data
    public static class SessionInfo {
        private String sessionId;
        private String deviceType;
        private String browser;
        private String os;
        private Long loginTime;
        private Long lastAccessTime;
        private String ip;
        private String location;
        private String tokenHash;
    }
}

