package com.example.studentcourse.student;

import jakarta.validation.Valid;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@Profile("mysql")
@RestController
@RequestMapping("/api/v1/admin/students")
public class StudentController {

    private final StudentService studentService;

    public StudentController(StudentService studentService) {
        this.studentService = studentService;
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> createStudent(@Valid @RequestBody CreateStudentRequest request) {
        Student created = studentService.createStudent(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(toResponseBody(created));
    }

    @GetMapping("/{studentId}")
    public ResponseEntity<Map<String, Object>> getStudentById(@PathVariable("studentId") Long studentId) {
        Student student = studentService.getStudentById(studentId);
        return ResponseEntity.ok(toResponseBody(student));
    }

    @PatchMapping("/{studentId}")
    public ResponseEntity<Map<String, Object>> updateStudent(
            @PathVariable("studentId") Long studentId, @Valid @RequestBody UpdateStudentRequest request) {
        Student updated = studentService.updateStudent(studentId, request);
        return ResponseEntity.ok(toResponseBody(updated));
    }

    private static Map<String, Object> toResponseBody(Student student) {
        return Map.of(
                "id", student.getId(),
                "studentNo", student.getStudentNo(),
                "name", student.getName(),
                "majorId", student.getMajorId(),
                "entryYear", student.getEntryYear(),
                "enrollmentStatus", toApiEnrollmentStatus(student.getEnrollmentStatus())
        );
    }

    private static String toApiEnrollmentStatus(int code) {
        return switch (code) {
            case 1 -> "NORMAL";
            case 2 -> "GRADUATED";
            case 3 -> "SUSPENDED";
            case 4 -> "WITHDRAWN";
            default -> throw new IllegalStateException("未知学籍状态码: " + code);
        };
    }
}
