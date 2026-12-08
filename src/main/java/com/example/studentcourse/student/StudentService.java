package com.example.studentcourse.student;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class StudentService {
    public void createStudent(CreateStudentRequest request) {

        // 第一条业务校验：学号前四位必须与入学年份一致
        String studentNoYear = request.getStudentNo().substring(0, 4);
        String entryYear = String.valueOf(request.getEntryYear());
        if (!studentNoYear.equals(entryYear)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "学号前四位必须与入学年份一致");
        }
    }
}
