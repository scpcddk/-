package com.example.studentcourse.student;

import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface StudentMapper {

    long countStudents();
}
