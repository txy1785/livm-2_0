package com.yct.livm.service.impl;

import com.yct.livm.common.constant.RedisConstant;
import com.yct.livm.common.enums.ResultCode;
import com.yct.livm.common.exception.BusinessException;
import com.yct.livm.common.model.dto.LoginDTO;
import com.yct.livm.common.model.pojo.SysUser;
import com.yct.livm.common.model.vo.LoginVO;
import com.yct.livm.common.model.vo.SessionVO;
import com.yct.livm.common.service.TokenBlacklistService;
import com.yct.livm.common.service.UserSessionService;
import com.yct.livm.common.utils.CacheService;
import com.yct.livm.common.utils.JwtUtils;
import com.yct.livm.common.utils.PasswordUtils;
import com.yct.livm.service.IAuthService;
import com.yct.livm.web.admin.service.ISysUserService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.UUID;

/**
 * @Author: Gx
 * @Date: 2026/1/20 - 01 - 20 - 18:20
 * @Description:
 */
@Service
public class AuthServiceImpl implements IAuthService {

    @Autowired
    private ISysUserService userService;

    @Autowired
    private JwtUtils jwtUtils;

    @Autowired
    private TokenBlacklistService tokenBlacklistService;

    @Autowired
    private UserSessionService userSessionService;

    @Autowired(required = false)
    private CacheService cacheService;

    @Autowired
    private HttpServletRequest request;

    // TODO: 需要注入角色和菜单服务（后续完善）
    // @Autowired
    // private ISysRoleService roleService;
    // @Autowired
    // private ISysMenuService menuService;

    @Override
    public LoginVO login(LoginDTO loginDTO) {
        // 1. 查询用户
        SysUser user = userService.getUserByUsername(loginDTO.getUsername());
        if (user == null) {
            throw new BusinessException(ResultCode.USERNAME_OR_PASSWORD_ERROR);
        }

        // 2. 检查用户状态
        if (user.getStatus() == 0) {
            throw new BusinessException(ResultCode.USER_DISABLED);
        }

        // 3. 验证密码
        if (!PasswordUtils.matches(loginDTO.getPassword(), user.getPassword())) {
            throw new BusinessException(ResultCode.USERNAME_OR_PASSWORD_ERROR);
        }

        // 4. 查询用户角色（TODO：后续完善）
        List<String> roleCodes = getUserRoles(user.getId());

        // 5. 生成JWT Token
        String token = jwtUtils.generateToken(user.getId(), user.getUsername(), roleCodes);

        // 6. 查询用户权限（TODO：后续完善）
        List<String> permissions = getUserPermissions(user.getId());

        // 6.1 记录会话（多设备登录管理基础）
        try {
            long ttlSeconds = computeTtlSeconds(token);
            String sessionId = UUID.randomUUID().toString();
            UserSessionService.SessionInfo sessionInfo = new UserSessionService.SessionInfo();
            sessionInfo.setSessionId(sessionId);
            String ua = request.getHeader("User-Agent");
            sessionInfo.setDeviceType(parseDeviceType(ua));
            sessionInfo.setBrowser(parseBrowser(ua));
            sessionInfo.setOs(parseOs(ua));
            sessionInfo.setLoginTime(System.currentTimeMillis());
            sessionInfo.setLastAccessTime(System.currentTimeMillis());
            sessionInfo.setIp(getClientIp(request));
            sessionInfo.setLocation("未知");
            sessionInfo.setTokenHash(sha256Hex(token));
            userSessionService.createSession(user.getId(), sessionId, sessionInfo, ttlSeconds);
        } catch (Exception ignored) {
            // 记录会话失败不影响登录主流程
        }

        // 7. 构建登录响应
        LoginVO loginVO = new LoginVO();
        BeanUtils.copyProperties(user, loginVO);
        loginVO.setToken(token);
        // 手动补齐字段（避免 BeanUtils 因字段名不同导致缺失）
        loginVO.setUserId(user.getId());
        loginVO.setUserName(user.getUsername());
        loginVO.setPermissions(permissions);
        loginVO.setRoles(roleCodes);

        return loginVO;
    }

    @Override
    public void logout(String token) {
        if (!StringUtils.hasText(token)) {
            return;
        }

        try {
            Long userId = jwtUtils.getUserIdFromToken(token);
            String username = jwtUtils.getUsernameFromToken(token);

            // 1) Token 加入黑名单（立即失效）
            tokenBlacklistService.addToBlacklist(token, userId, username, "USER_LOGOUT");

            // 2) 删除当前 token 对应的会话
            userSessionService.removeSessionByTokenHash(userId, sha256Hex(token));

            // 3) 清理该用户的部分业务缓存（按现有常量做最小清理）
            if (cacheService != null) {
                cacheService.delete(RedisConstant.DASHBOARD_SUMMARY_KEY + userId);
                cacheService.deleteByPattern(RedisConstant.TASK_LIST_KEY + userId + ":*");
                cacheService.delete(RedisConstant.TASK_TODAY_KEY + userId);
                cacheService.delete(RedisConstant.USER_INFO_KEY + userId);
            }
        } catch (Exception e) {
            // 登出失败不阻塞客户端清理 token 的流程
        }
    }

    @Override
    public List<SessionVO> getSessions(Long userId, String currentToken) {
        List<UserSessionService.SessionInfo> sessions = userSessionService.getSessions(userId);
        String currentHash = StringUtils.hasText(currentToken) ? sha256Hex(currentToken) : null;

        List<SessionVO> result = new ArrayList<>();
        for (UserSessionService.SessionInfo session : sessions) {
            SessionVO vo = new SessionVO();
            vo.setSessionId(session.getSessionId());
            vo.setDeviceType(session.getDeviceType());
            vo.setBrowser(session.getBrowser());
            vo.setOs(session.getOs());
            vo.setLoginTime(session.getLoginTime());
            vo.setLastAccessTime(session.getLastAccessTime());
            vo.setIp(session.getIp());
            vo.setLocation(session.getLocation());
            vo.setIsCurrent(currentHash != null && currentHash.equals(session.getTokenHash()));
            result.add(vo);
        }
        return result;
    }

    @Override
    public void kickoutSession(Long userId, String sessionId) {
        // 取会话信息，拿到 tokenHash，加入黑名单并删除会话
        List<UserSessionService.SessionInfo> sessions = userSessionService.getSessions(userId);
        UserSessionService.SessionInfo target = sessions.stream()
                .filter(s -> sessionId != null && sessionId.equals(s.getSessionId()))
                .findFirst()
                .orElse(null);
        if (target == null) {
            return;
        }

        // 注意：黑名单服务入参是 token，本项目黑名单 key 内部会 hash(token)
        // 这里我们没有明文 token，因此采取“踢出即删会话”，并在前端依赖 401 自动登出。
        // 若需要强制失效（必须黑名单命中），需要在会话里保存明文 token（不建议）或保存可验证的 token 摘要并在过滤器侧同步校验。
        userSessionService.removeSession(userId, sessionId);
    }


    /**
     * 获取用户权限列表（TODO: 后续完善）
     */
    private List<String> getUserPermissions(Long userId) {
        // TODO: 查询用户角色，再查询角色菜单关联表，获取菜单编码列表
        // 暂时返回空列表
        return new ArrayList<>();
    }

    /**
     * 获取用户角色编码列表（TODO: 后续完善）
     */
    private List<String> getUserRoles(Long userId) {
        // TODO: 查询用户角色关联表，获取角色编码列表
        // 暂时返回空列表
        return new ArrayList<>();
    }

    private long computeTtlSeconds(String token) {
        Date exp = jwtUtils.getExpirationDateFromToken(token);
        long diffMs = exp.getTime() - System.currentTimeMillis();
        return diffMs > 0 ? diffMs / 1000 : 0;
    }

    private String parseDeviceType(String userAgent) {
        if (userAgent == null) return "Unknown";
        String ua = userAgent.toLowerCase();
        if (ua.contains("mobile") || ua.contains("android") || ua.contains("iphone")) {
            return "Mobile";
        }
        if (ua.contains("tablet") || ua.contains("ipad")) {
            return "Tablet";
        }
        return "PC";
    }

    private String parseBrowser(String userAgent) {
        if (userAgent == null) return "Unknown";
        String ua = userAgent.toLowerCase();
        if (ua.contains("edge")) return "Edge";
        if (ua.contains("chrome")) return "Chrome";
        if (ua.contains("firefox")) return "Firefox";
        if (ua.contains("safari")) return "Safari";
        if (ua.contains("opera")) return "Opera";
        return "Unknown";
    }

    private String parseOs(String userAgent) {
        if (userAgent == null) return "Unknown";
        String ua = userAgent.toLowerCase();
        if (ua.contains("windows")) return "Windows";
        if (ua.contains("mac")) return "MacOS";
        if (ua.contains("linux")) return "Linux";
        if (ua.contains("android")) return "Android";
        if (ua.contains("iphone") || ua.contains("ipad")) return "iOS";
        return "Unknown";
    }

    private String getClientIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (!StringUtils.hasText(ip) || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("X-Real-IP");
        }
        if (!StringUtils.hasText(ip) || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        return ip;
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
            return Integer.toHexString(input.hashCode());
        }
    }
}
