package com.yct.livm.web.front.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yct.livm.common.model.pojo.SysNote;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 14:57
 * @Description:
 */
@Mapper
public interface SysNoteMapper extends BaseMapper<SysNote> {

    @Select("select count(`id`) from sys_note where (user_id = #{userId} AND del_flag = 0 AND folder_id = #{folderId})")
    Integer selectByFolderId(@Param("folderId")Long folderId, @Param("userId")Long userId);
}
