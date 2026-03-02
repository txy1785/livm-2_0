package com.yct.livm.controller;

import com.yct.livm.common.model.vo.Result;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;
import java.util.Properties;

/**
 * 缓存监控控制器
 */
@RestController
@RequestMapping("/admin/monitor/cache")
@RequiredArgsConstructor
public class CacheMonitorController {

    private final RedisTemplate<String, Object> redisTemplate;

    /**
     * 获取 Redis 信息
     */
    @GetMapping("/info")
    public Result<Map<String, Object>> getCacheInfo() {
        Properties info = redisTemplate.execute(
                connection -> connection.serverCommands().info(),
                false
        );

        Map<String, Object> result = new HashMap<>();
        if (info != null) {
            result.put("used_memory", info.getProperty("used_memory_human"));
            result.put("connected_clients", info.getProperty("connected_clients"));
            result.put("total_commands_processed", info.getProperty("total_commands_processed"));
            result.put("keyspace_hits", info.getProperty("keyspace_hits"));
            result.put("keyspace_misses", info.getProperty("keyspace_misses"));

            // 计算命中率
            long hits = Long.parseLong(info.getProperty("keyspace_hits", "0"));
            long misses = Long.parseLong(info.getProperty("keyspace_misses", "0"));
            double hitRate = hits + misses > 0 ? (double) hits / (hits + misses) * 100 : 0;
            result.put("hit_rate", String.format("%.2f%%", hitRate));
        }

        return Result.success(result);
    }

    /**
     * 获取缓存 Key 数量
     */
    @GetMapping("/keys/count")
    public Result<Long> getKeyCount() {
        Long count = redisTemplate.execute(
                connection -> connection.serverCommands().dbSize(),
                false
        );
        return Result.success(count);
    }
}

