package com.example.studentcourse.student;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class CreateStudentRequest {

    @NotBlank(message = "学号不能为空")
    @Pattern(regexp = "[0-9]{8}", message = "学号必须为恰好8位数字")
    private String studentNo;

    @NotBlank(message = "学生姓名不能为空")
    @Size(max = 100, message = "学生姓名不能超过100个字符")
    private String name;

    @NotNull(message = "专业ID不能为空")
    private Long majorId;

    @NotNull(message = "入学年份不能为空")
    private Integer entryYear;
    private String enrollmentStatus;
}
