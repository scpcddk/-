package com.example.studentcourse.major;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface MajorMapper {

    /**
     * 按专业ID查询招生状态（1=正常招生，其他=暂停招生或已撤销）
     */
    Integer selectStatusById(@Param("id") Long id);
}
