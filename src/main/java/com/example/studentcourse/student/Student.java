package com.example.studentcourse.student;

import lombok.Data;

@Data
public class Student {

    /**
     * 自增主键，由 MyBatis insert 后自动回填
     */
    private Long id;

    private String studentNo;

    private String name;

    private Long majorId;

    private Integer entryYear;

    /**
     * 学籍状态：1-在读(NORMAL)，2-毕业(GRADUATED)，3-休学(SUSPENDED)，4-退学(WITHDRAWN)
     */
    private Integer enrollmentStatus;
}