package com.yct.livm.common.utils;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.security.Key;
import java.util.*;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 11:02
 * @Description: JWT工具类
 */
@Component
public class JwtUtils {

    @Value("${jwt.secret:life-manager-secret-key-2026-very-long-secret-key-for-security}")
    private String secret;

    @Value("${jwt.expiration:86400000}") // 默认24小时（毫秒）
    private Long expiration;

    /**
     * 生成Token
     * @param userId
     * @param username
     * @return
     */
    public String generateToken(Long userId, String username) {
        Map<String, Object> claims = new HashMap<>();
        claims.put("userId", userId);
        claims.put("username", username);
        return generateToken(claims);
    }

    /**
     * 生成Token（带角色信息）
     * @param userId 用户ID
     * @param username 用户名
     * @param roleCodes 角色编码列表
     * @return Token字符串
     */
    public String generateToken(Long userId, String username, List<String> roleCodes) {
        Map<String, Object> claims = new HashMap<>();
        claims.put("userId", userId);
        claims.put("username", username);
        claims.put("roleCodes", roleCodes);
        return generateToken(claims);
    }

    /**
     * 生成Token
     * @param claims
     * @return
     */
    public String generateToken(Map<String, Object> claims) {
        // 1. token 签发时间iat
        Date now = new Date();
        // 2. 计算 token 的过期时间：当前时间 + 过期时长（毫秒）
        Date expiryDate = new Date(now.getTime() + expiration);

        // 3. 生成HMAC-SHA算法的安全密钥（核心：保证Token不被篡改）
        SecretKey key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));

        // 4. 构建JWT token并返回最终字符串
        return Jwts.builder()
                // 放入自定义声明（如：userId、username之类的信息，对应JWT的Payload部分）
                .claims(claims)
                // 设置Token的签发时间（JWT标准字段：iat）
                .issuedAt(now)
                // 设置Token的过期时间（JWT标准字段：exp）
                .expiration(expiryDate)
                // 用生成的密钥对Token签名（默认用HMAC-SHA256/512，根据密钥长度自动适配）
                .signWith(key)
                // 压缩并生成最终的JWT字符串（Base64编码+签名拼接）
                .compact();
    }

    /**
     * 从Token中获取Claims
     * @param token
     * @return
     */
    private Claims getClaimsFromToken(String token) {
        // 1. 生成和【生成Token时】完全一致的HMAC-密钥（核心：签名验证的关键）
        SecretKey key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));

        // 2. 构建JWT解析器 -> 验证签名 -> 解析Token -> 提取有效载荷
        return Jwts.parser()
                // 设置签名验证密钥：告诉解析器用这个密钥验证Token签名是否合法
                .verifyWith(key)
                // 构建最终的解析器实例（完成解析器配置）
                .build()
                // 解析Token并验证：包含签名校验、格式校验、时间校验（如过期）
                .parseSignedClaims(token)
                // 从解析结果中提示有效载荷（Claims）
                .getPayload();
    }

    /**
     * 从Token中获取用户ID
     * @param token
     * @return
     */
    public Long getUserIdFromToken(String token) {
        Claims claims = getClaimsFromToken(token);
        return Long.valueOf(claims.get("userId").toString());
    }

    /**
     * 从Token中获取用户名
     */
    public String getUsernameFromToken(String token) {
        Claims claims = getClaimsFromToken(token);
        return claims.get("username").toString();
    }

    /**
     * 从Token中获取角色列表
     * @SuppressWarnings 注意：加这个注解的目的：不是消除问题，而是合理抑制无意义的警告
     * （因为在业务上明确知道 Token 里的roles字段存的是List<String>，这个强转是安全的）。
     */
    @SuppressWarnings("unchecked") // 抑制“未检查的类型转换”警告
    public List<String> getRolesFromToken(String token) {
        // 1. 先调用已经实现的解析方法，获取Token的有效载荷（Claims）
        //  这一步已经保证Token合法：签名正确、未过期、格式正常
        Claims claims = getClaimsFromToken(token);

        // 2. 从Claims中取出key为“roles”的字段，先存为Object类型（因为不确定实际类型）
        Object roles = claims.get("roles");

        // 3. 累心安全校验：判断取出的roles是否是List类型（不管泛型）
        if(roles instanceof List<?>){
            // 4. 是List类型则强转为List<String>并返回
            return (List<String>) roles;
        }

        // 5. 不是List类型（或roles为null），则返回空列表（避免返回null导致空指针）
        return new ArrayList<>();
    }

    /**
     * 验证token是否有效
     */
    public boolean validateToken(String token) {
        try {
            Claims claims = getClaimsFromToken(token);
            return !claims.getExpiration().before(new Date());
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * 获取Token到期时间
     */
    public Date getExpirationDateFromToken(String token) {
        Claims claims = getClaimsFromToken(token);
        return claims.getExpiration();
    }



}
