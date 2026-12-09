package com.example.studentcourse.student;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class UpdateStudentRequest {

    @NotBlank(message = "学生姓名不能为空")
    @Size(max = 100, message = "学生姓名不能超过100个字符")
    private String name;
}
