package com.yct.livm.config;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 15:06
 * @Description: Spring Security 配置类
 */
@Configuration
@EnableWebSecurity
@EnableMethodSecurity(prePostEnabled = true) // 启用方法级权限认证
public class SecurityConfig {

    @Autowired
    private JwtAuthenticationFilter jwtAuthenticationFilter;

    /**
     * 密码编辑器
     */
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    /**
     * 认证管理器
     */
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
                // 禁用CSRF（因为使用JWT，不需要CSRF保护）
                .csrf(csrf -> csrf.disable())

                // 配置Session策略为无状态（因为使用JWT）
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))

                // 配置请求权限
                .authorizeHttpRequests(auth -> auth
                        // 公开接口（不需要认证）
                        .requestMatchers(
                                "api/auth/login", // 登录接口
                                "api/auth/register", // 注册接口
                                "error",    // 错误页面
                                "/favicon.ico"  //图标
                        ).permitAll()

                        // 前台接口需要认证
                        .requestMatchers("/api/front/**").authenticated()

                        // 后台管理接口需要认证（后续可以添加角色权限认证）
                        .requestMatchers("/api/admin/**").authenticated()

                        // 其他请求需要认证
                        .anyRequest().authenticated()
                )

                // 添加JWT过滤器（在UsernamePasswordAuthenticationFilter之前）
                .addFilterBefore(jwtAuthenticationFilter,
                        UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }

    /**
     * 配置安全过滤器链
     * 暂时允许所有请求通过，后续会添加认证和授权
     */
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                // 禁用 CSRF（跨站请求伪造）保护，因为使用 REST API
                .csrf(csrf -> csrf.disable())
                // 配置请求授权
                .authorizeHttpRequests(auth -> auth
                        // 允许所有请求通过
                        .anyRequest().permitAll()
                )
                // 禁用 Session（使用无状态认证）
                .sessionManagement(session -> session
                        .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
                );

        return http.build();
    }
}
