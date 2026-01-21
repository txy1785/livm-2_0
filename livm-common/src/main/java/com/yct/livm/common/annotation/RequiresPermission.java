package com.yct.livm.common.annotation;

import com.yct.livm.common.model.dto.LoginDTO;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * @Author: Gx
 * @Date: 2026/1/21 - 01 - 21 - 9:24
 * @Description: 权限注解（用于方法级控制）
 */
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface RequiresPermission {

    /**
     * 需要的权限编码（菜单编码）
     * @return
     */
    String[] value() default {};

    /**
     * 逻辑关系：AND-需要所有权限，OR-需要任一权限
     */
    Logical logical() default Logical.AND;

    enum Logical {
        AND, OR
    }
}
