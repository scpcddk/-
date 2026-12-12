package com.example.studentcourse.student;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface StudentMapper {

    long countStudents();
    int insert(Student student);

    Student selectById(@Param("studentId") Long studentId);

    Student selectByIdForUpdate(@Param("studentId") Long studentId);

    int updateName(@Param("studentId") Long studentId, @Param("name") String name);

    int updateEnrollmentStatus(@Param("studentId") Long studentId, @Param("newStatus") int newStatus);
}
