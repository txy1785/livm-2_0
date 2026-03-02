package com.yct.livm.config;

import com.yct.livm.common.service.TokenBlacklistService;
import com.yct.livm.common.utils.JwtUtils;
import com.yct.livm.common.utils.StringUtils;
import com.yct.livm.service.impl.UserDetailsServiceImpl;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 17:06
 * @Description: JWT认证过滤器
 * OncePerRequestFilter：保证一个 HTTP 请求只会被这个过滤器处理一次。
 */
@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    @Autowired
    private JwtUtils jwtUtils;

    @Autowired
    private UserDetailsServiceImpl userDetailsService;

    @Autowired
    private TokenBlacklistService tokenBlacklistService;

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain)
            throws ServletException, IOException {

        try {
            // 1.从请求头中获取Token
            String jwt = this.getJwtFromRequest(request);

            // 2.如果Token存在，先检查黑名单（登出后立即失效）
            if (StringUtils.hasText(jwt) && tokenBlacklistService.isBlacklisted(jwt)) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                response.setCharacterEncoding(StandardCharsets.UTF_8.name());
                response.setContentType(MediaType.APPLICATION_JSON_VALUE);
                response.getWriter().write("{\"code\":401,\"message\":\"Token已失效，请重新登录\",\"data\":null}");
                return;
            }

            // 3.如果Token存在且有效，则设置认证信息
            if (StringUtils.hasText(jwt) && jwtUtils.validateToken(jwt)) {
                // 3.从Token中获取用户名
                String username = jwtUtils.getUsernameFromToken(jwt);

                // 4.从SecurityContext中获取认证信息，如果为空则创建
                if (SecurityContextHolder.getContext().getAuthentication() == null) {

                    // 5.加载用户详情
                    UserDetails userDetails = userDetailsService.loadUserByUsername(username);

                    // 6.创建认证Token
                    UsernamePasswordAuthenticationToken authentication = new UsernamePasswordAuthenticationToken(
                            userDetails,
                            null,
                            userDetails.getAuthorities()
                    );

                    // 7.设置到SecurityContext
                    SecurityContextHolder.getContext().setAuthentication(authentication);

                    // 8.
                    Long userId = jwtUtils.getUserIdFromToken(jwt);
                    authentication.setDetails(userId); // 存储用户ID
                }
            }
        } catch (Exception e) {
            logger.error("无法设置用户认证", e);
        }

        // 8.继续过滤器链
        filterChain.doFilter(request, response);

    }

    /**
     * 从请求头中获取JWT Token
     * Token格式：Authorization：Bearer <token>
     */
    private String getJwtFromRequest(HttpServletRequest request) {
        String bearerToken = request.getHeader("Authorization");
        if (StringUtils.hasText(bearerToken) && bearerToken.startsWith("Bearer ")) {
            return bearerToken.substring(7);
        }
        return null;
    }
}
