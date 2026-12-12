package com.example.studentcourse;

import com.example.studentcourse.student.StudentService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

import java.sql.SQLException;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@ActiveProfiles("mysql")
class StudentStatusTransactionTest {

    private static final String TEST_STUDENT_NO = "20269991";
    private static final long MISSING_OPERATOR_ID = -1L;

    @Autowired
    private StudentService studentService;

    @Autowired
    private JdbcTemplate jdbc;

    private Long studentId;

    @BeforeEach
    void createStudent() {
        assertEquals("course_selection_test", jdbc.queryForObject("SELECT DATABASE()", String.class));
        assertEquals(1, jdbc.queryForObject("""
                SELECT COUNT(*) FROM information_schema.tables
                WHERE table_schema = DATABASE() AND table_name = 'student_status_event'
                """, Integer.class), "Install student_status_event in the test database first.");
        long majorId = jdbc.queryForObject(
                "SELECT id FROM major WHERE major_code = 'DEMO-CS'", Long.class);
        jdbc.update(
                "INSERT INTO student (student_no, name, major_id, entry_year) VALUES (?, ?, ?, ?)",
                TEST_STUDENT_NO, "Status transaction test", majorId, 2026);
        studentId = jdbc.queryForObject(
                "SELECT id FROM student WHERE student_no = ?", Long.class, TEST_STUDENT_NO);
    }

    @AfterEach
    void removeStudent() {
        if (studentId != null) {
            jdbc.update("DELETE FROM student_status_event WHERE student_id = ?", studentId);
            jdbc.update("DELETE FROM student WHERE id = ?", studentId);
        }
    }

    @Test
    void rollsBackStudentUpdateWhenEventInsertFails() {
        assertEquals(0, jdbc.queryForObject(
                "SELECT COUNT(*) FROM app_user WHERE id = ?", Integer.class, MISSING_OPERATOR_ID));
        assertEquals(1, readStatus());

        var failure = assertThrows(DataIntegrityViolationException.class,
                () -> studentService.changeEnrollmentStatus(
                        studentId, 3, "Rollback test", MISSING_OPERATOR_ID));
        var sqlError = assertInstanceOf(SQLException.class, failure.getMostSpecificCause());
        assertEquals("23000", sqlError.getSQLState());
        int errorCode = sqlError.getErrorCode();
        assertTrue(errorCode == 1216 || errorCode == 1452, sqlError::getMessage);
        if (errorCode == 1452) {
            assertTrue(sqlError.getMessage().contains("fk_student_status_event_app_user"));
        }

        assertEquals(1, readStatus());
        assertEquals(0, countEvents());
    }

    @Test
    void commitsStudentAndEventOnceWhenSameStatusIsResubmitted() {
        long operatorId = jdbc.queryForObject(
                "SELECT id FROM app_user WHERE username = 'demo-admin'", Long.class);
        String reason = "Suspension test";

        assertEquals(3, studentService.changeEnrollmentStatus(studentId, 3, reason, operatorId)
                .getEnrollmentStatus());
        assertEquals(3, readStatus());
        assertEquals(1, countEvents());
        assertEquals(1, jdbc.queryForObject("""
                SELECT COUNT(*) FROM student_status_event
                WHERE student_id = ? AND old_status = 1 AND new_status = 3
                    AND operator_user_id = ? AND reason = ?
                """, Integer.class, studentId, operatorId, reason));

        assertEquals(3, studentService.changeEnrollmentStatus(studentId, 3, reason, operatorId)
                .getEnrollmentStatus());
        assertEquals(3, readStatus());
        assertEquals(1, countEvents());
    }

    private int readStatus() {
        return jdbc.queryForObject(
                "SELECT enrollment_status FROM student WHERE id = ?", Integer.class, studentId);
    }

    private int countEvents() {
        return jdbc.queryForObject(
                "SELECT COUNT(*) FROM student_status_event WHERE student_id = ?", Integer.class, studentId);
    }
}
