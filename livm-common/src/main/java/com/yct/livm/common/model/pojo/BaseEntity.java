package com.yct.livm.common.model.pojo;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * @Author: Gx
 * @Date: 2026/1/15 - 01 - 15 - 14:32
 * @Description: 所有实体类的通用父类
 *          包含：主键ID、创建时间、更新时间、删除标志（逻辑删除）
 */
@Data
public class BaseEntity {

    /**
     * 主键ID
     * 使用修饰符 protected 修饰，子类可访问，不对外暴露
     */
    @TableId(type = IdType.AUTO)
    protected Long id;

    @TableField(value = "create_time", fill = FieldFill.INSERT)
    protected LocalDateTime createTime;

    @TableField(value = "update_time", fill = FieldFill.INSERT_UPDATE)
    protected LocalDateTime updateTime;

    /**
     * 删除标志：0-未删除，1-已删除
     * @TableLogic 当字段被标记，Mybatis plus 在更新时可能会忽略该字段，
     *      此时使用updateById()会检查字段策略，会跳过更新此字段
     *      解决办法：使用lambdaUpdateWrapper可以绕过。
     */
    @TableLogic(value = "0", delval = "1")
    @TableField("del_flag")
    protected Integer delFlag;
}
