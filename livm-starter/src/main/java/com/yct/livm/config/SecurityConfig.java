package com.yct.livm.config;

import jakarta.servlet.DispatcherType;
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
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.Arrays;
import java.util.List;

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

    @Autowired
    private CustomAuthenticationEntryPoint customAuthenticationEntryPoint;

    @Autowired
    private CustomAccessDeniedHandler customAccessDeniedHandler;

    /**
     * 密码编辑器
     */
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    /**
     * 单一的安全过滤链配置
     * - 关闭 CSRF（使用 JWT）
     * - 无状态 Session
     * - 配置公开接口和受保护接口
     * - 挂载 JWT 过滤器
     */
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                // 禁用CSRF（因为使用JWT，不需要CSRF保护）
                .csrf(csrf -> csrf.disable())

                // 配置CORS
                .cors(cors -> cors.configurationSource(corsConfigurationSource()))

                // 配置Session策略为无状态（因为使用JWT）
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))

                // 配置请求权限
                .authorizeHttpRequests(auth -> auth
                        // 允许异步分发（SSE/Streaming 在 ASYNC 派发阶段会再次经过过滤链）
                        .dispatcherTypeMatchers(DispatcherType.ASYNC).permitAll()

                        // 公开接口（不需要认证）
                        // 注意：由于 context-path 是 /api，Spring Security 的 requestMatchers 匹配的是去掉 context-path 后的路径
                        // 例如：请求 /api/files/xxx，在 Security 中应该匹配 /files/**
                        // 重要：顺序很重要，更具体的路径应该放在前面
                        .requestMatchers(
                                "front/health/exercise-types", // 获取运动类型列表
                                "/files/**",          // 文件访问接口（通过路径访问，允许匿名）- 去掉 context-path
                                "/front/files/access/**",  // 文件访问接口（通过ID访问，允许匿名）
                                "/front/files/thumbnails/**",  // 缩略图访问接口（允许匿名）
                                "/auth/login",        // 登录接口
                                "/auth/register",     // 注册接口
                                "/error",             // 错误页面
                                "/favicon.ico"        // 图标
                        ).permitAll()

                        // 前台接口需要认证（文件上传、删除等操作需要认证）
                        // 注意：去掉 context-path 前缀
                        .requestMatchers("/front/**").authenticated()

                        // 后台管理接口需要认证（后续可以添加角色权限认证）
                        .requestMatchers("/admin/**").authenticated()

                        // 其他请求需要认证
                        .anyRequest().authenticated()
                )

                // 配置异常处理
                .exceptionHandling(exception -> exception
                        // 未认证时（未登录或Token无效）返回401
                        .authenticationEntryPoint(customAuthenticationEntryPoint)
                        // 已认证但无权限时返回403
                        .accessDeniedHandler(customAccessDeniedHandler)
                )

                // 添加JWT过滤器（在UsernamePasswordAuthenticationFilter之前）
                .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }

    /**
     * CORS 配置
     */
    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration configuration = new CorsConfiguration();
        configuration.setAllowedOriginPatterns(List.of("*")); // 允许所有来源（生产环境应限制）
        configuration.setAllowedMethods(Arrays.asList("GET", "POST", "PUT", "DELETE", "OPTIONS", "PATCH"));
        configuration.setAllowedHeaders(List.of("*"));
        configuration.setAllowCredentials(true);
        configuration.setMaxAge(3600L); // 预检请求缓存时间

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", configuration);
        return source;
    }
}
