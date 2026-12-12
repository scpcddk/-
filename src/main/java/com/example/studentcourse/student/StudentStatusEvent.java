package com.example.studentcourse.student;

import java.time.LocalDateTime;

public record StudentStatusEvent(
        Long studentId,
        int oldStatus,
        int newStatus,
        String reason,
        Long operatorUserId,
        LocalDateTime changedAt
) {
}
