package com.yct.livm.common.service;

import com.yct.livm.common.utils.JwtUtils;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Date;
import java.util.concurrent.TimeUnit;

/**
 * Token 黑名单服务（Redis）
 *
 * 说明：
 * - Redis Key 不直接使用明文 token，避免 Key 过长/泄露风险；使用 SHA-256(token) 作为后缀
 * - TTL 使用 token 剩余有效期，避免与 jwt.expiration 不一致
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class TokenBlacklistService {

    private static final String BLACKLIST_PREFIX = "livm:token:blacklist:";

    private final RedisTemplate<String, Object> redisTemplate;
    private final JwtUtils jwtUtils;

    public void addToBlacklist(String token, Long userId, String username, String reason) {
        if (token == null || token.isBlank()) {
            return;
        }
        try {
            long ttlSeconds = computeTtlSeconds(token);
            if (ttlSeconds <= 0) {
                // token 已过期，写黑名单意义不大
                return;
            }

            String key = BLACKLIST_PREFIX + sha256Hex(token);

            BlacklistInfo info = new BlacklistInfo();
            info.setUserId(userId);
            info.setUsername(username);
            info.setLogoutTime(System.currentTimeMillis());
            info.setReason(reason);

            redisTemplate.opsForValue().set(key, info, ttlSeconds, TimeUnit.SECONDS);
            log.info("Token added to blacklist: userId={}, username={}, reason={}", userId, username, reason);
        } catch (Exception e) {
            log.error("Failed to add token to blacklist: userId={}, username={}", userId, username, e);
        }
    }

    public boolean isBlacklisted(String token) {
        if (token == null || token.isBlank()) {
            return false;
        }
        try {
            String key = BLACKLIST_PREFIX + sha256Hex(token);
            return Boolean.TRUE.equals(redisTemplate.hasKey(key));
        } catch (Exception e) {
            log.error("Failed to check token blacklist", e);
            // Redis 异常降级：允许请求通过（避免 Redis 故障影响主链路）
            return false;
        }
    }

    private long computeTtlSeconds(String token) {
        Date exp = jwtUtils.getExpirationDateFromToken(token);
        long diffMs = exp.getTime() - System.currentTimeMillis();
        return diffMs > 0 ? diffMs / 1000 : 0;
    }

    private static String sha256Hex(String input) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(input.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(hash.length * 2);
            for (byte b : hash) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            // 理论上不会发生；如果发生就退化为 input 的 hashCode
            return Integer.toHexString(input.hashCode());
        }
    }

    @Data
    public static class BlacklistInfo {
        private Long userId;
        private String username;
        private Long logoutTime;
        private String reason;
    }
}

