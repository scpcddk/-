package com.example.studentcourse;

import com.example.studentcourse.student.StudentMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
@ActiveProfiles("mysql")
public class StudentMapperTest {
    @Autowired
    private StudentMapper studentMapper;

    @Test
    public void countStudentsTest() {
        long count = studentMapper.countStudents();
        System.out.println(count);
    }
}
