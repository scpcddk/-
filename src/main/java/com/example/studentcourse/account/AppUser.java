package com.example.studentcourse.account;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AppUser {

    private Long id;
    private String username;
    private String passwordHash;
    private Long studentId;
    private Long teacherId;
    private Integer accountStatus;
}
