package com.yct.livm.common.utils;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;

/**
 * 缓存服务工具类
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class CacheService {

    private final RedisTemplate<String, Object> redisTemplate;

    /**
     * 获取缓存，如果不存在则加载
     *
     * @param key    缓存 Key
     * @param ttl    过期时间（秒）
     * @param loader 数据加载器
     * @param <T>    数据类型
     * @return 缓存数据
     */
    @SuppressWarnings("unchecked")
    public <T> T getOrLoad(String key, long ttl, Supplier<T> loader) {
        try {
            // 先查缓存
            T value = (T) redisTemplate.opsForValue().get(key);
            if (value != null) {
                log.debug("Cache hit: {}", key);
                return value;
            }

            // 缓存未命中，加载数据
            log.debug("Cache miss: {}, loading from database", key);
            value = loader.get();

            if (value != null) {
                // 存入缓存
                redisTemplate.opsForValue().set(key, value, ttl, TimeUnit.SECONDS);
            }

            return value;
        } catch (Exception e) {
            log.error("Cache operation failed for key: {}", key, e);
            // 缓存异常时，直接加载数据
            return loader.get();
        }
    }

    /**
     * 设置缓存
     *
     * @param key   缓存 Key
     * @param value 缓存值
     * @param ttl   过期时间（秒）
     */
    public void set(String key, Object value, long ttl) {
        try {
            redisTemplate.opsForValue().set(key, value, ttl, TimeUnit.SECONDS);
        } catch (Exception e) {
            log.error("Cache set failed for key: {}", key, e);
        }
    }

    /**
     * 获取缓存
     *
     * @param key 缓存 Key
     * @param <T> 数据类型
     * @return 缓存数据
     */
    @SuppressWarnings("unchecked")
    public <T> T get(String key) {
        try {
            return (T) redisTemplate.opsForValue().get(key);
        } catch (Exception e) {
            log.error("Cache get failed for key: {}", key, e);
            return null;
        }
    }

    /**
     * 删除缓存
     *
     * @param key 缓存 Key
     */
    public void delete(String key) {
        try {
            redisTemplate.delete(key);
            log.debug("Cache deleted: {}", key);
        } catch (Exception e) {
            log.error("Cache delete failed for key: {}", key, e);
        }
    }

    /**
     * 批量删除缓存
     *
     * @param keys 缓存 Key 集合
     */
    public void delete(Collection<String> keys) {
        try {
            redisTemplate.delete(keys);
            log.debug("Cache deleted: {}", keys);
        } catch (Exception e) {
            log.error("Cache delete failed for keys: {}", keys, e);
        }
    }

    /**
     * 删除匹配模式的缓存
     *
     * @param pattern Key 模式（如：livm:user:*）
     */
    public void deleteByPattern(String pattern) {
        try {
            var keys = redisTemplate.keys(pattern);
            if (keys != null && !keys.isEmpty()) {
                redisTemplate.delete(keys);
                log.debug("Cache deleted by pattern: {}, count: {}", pattern, keys.size());
            }
        } catch (Exception e) {
            log.error("Cache delete by pattern failed: {}", pattern, e);
        }
    }

    /**
     * 判断缓存是否存在
     *
     * @param key 缓存 Key
     * @return 是否存在
     */
    public boolean hasKey(String key) {
        try {
            return Boolean.TRUE.equals(redisTemplate.hasKey(key));
        } catch (Exception e) {
            log.error("Cache hasKey failed for key: {}", key, e);
            return false;
        }
    }

    /**
     * 设置缓存过期时间
     *
     * @param key 缓存 Key
     * @param ttl 过期时间（秒）
     * @return 是否设置成功
     */
    public boolean expire(String key, long ttl) {
        try {
            return Boolean.TRUE.equals(redisTemplate.expire(key, ttl, TimeUnit.SECONDS));
        } catch (Exception e) {
            log.error("Cache expire failed for key: {}", key, e);
            return false;
        }
    }
}

