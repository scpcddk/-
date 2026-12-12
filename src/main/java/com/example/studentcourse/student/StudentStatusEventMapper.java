package com.example.studentcourse.student;

import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface StudentStatusEventMapper {

    int insert(StudentStatusEvent event);
}
