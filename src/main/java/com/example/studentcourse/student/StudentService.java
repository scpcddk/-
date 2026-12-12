package com.example.studentcourse.student;

import com.example.studentcourse.major.MajorMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.ZoneOffset;

@Profile("mysql")
@Service
@RequiredArgsConstructor
public class StudentService {

    private final MajorMapper majorMapper;
    private final StudentMapper studentMapper;
    private final StudentStatusEventMapper studentStatusEventMapper;
    private final Clock clock;

    @Transactional(rollbackFor = Exception.class)
    public Student createStudent(CreateStudentRequest request) {

        // 1. 校验学号前四位与入学年份是否一致
        String trimmedStudentNo = request.getStudentNo().trim();
        String entryYear = String.valueOf(request.getEntryYear());
        if (trimmedStudentNo.length() < 4 || !trimmedStudentNo.substring(0, 4).equals(entryYear)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "学号前四位必须与入学年份一致");
        }

        // 2. 查询专业并校验招生状态（MAJ-01）
        Integer majorStatus = majorMapper.selectStatusByIdForUpdate(request.getMajorId());
        if(majorStatus == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"所属专业不存在");
        }
        if (majorStatus != 1) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "该专业当前暂停招生或已撤销，无法新增学生");
        }

        // 3. 组装实体并转换学籍状态
        Student student = new Student();
        student.setStudentNo(request.getStudentNo().trim());
        student.setName(request.getName().trim());
        student.setMajorId(request.getMajorId());
        student.setEntryYear(request.getEntryYear());
        student.setEnrollmentStatus(resolveEnrollmentStatus(request.getEnrollmentStatus()));

        // 4. 写入数据库，自增 ID 会自动回填到 student.id
        // 唯一约束,把该冲突转换成 409 Conflict
        try {
            studentMapper.insert(student);
        } catch (DuplicateKeyException ex) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "学号已存在", ex);
        }
        return student;
    }

    private Integer resolveEnrollmentStatus(String rawStatus) {
        if (rawStatus == null) {
            return 1;// 省略或传 null 默认在读
        }
        if (rawStatus.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"enrollmentStatus 不能为空白字符串");
        }
        return switch (rawStatus.trim()) {
            case "NORMAL" -> 1;
            case "GRADUATED" -> 2;
            case "SUSPENDED" -> 3;
            case "WITHDRAWN" -> 4;
            default -> throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "未知的学籍状态: " + rawStatus);
        };
    }

    public Student getStudentById(Long studentId) {
        Student student = studentMapper.selectById(studentId);
        if (student == null) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND,"学生不存在");
        }
        return student;
    }

    @Transactional
    public Student updateStudent(Long studentId, UpdateStudentRequest request) {
        String name = request.getName().trim();
        studentMapper.updateName(studentId, name);
        return getStudentById(studentId);
    }

    private boolean isAllowedTransition(int oldStatus, int newStatus) {
        return switch (oldStatus) {
            case 1 -> newStatus == 2 || newStatus == 3 || newStatus == 4;
            case 3 -> newStatus == 1 || newStatus == 4;
            default -> false;
        };
    }

    @Transactional
    public Student changeEnrollmentStatus(Long studentId, int newStatus, String reason, Long operatorUserId) {
        Student student = studentMapper.selectByIdForUpdate(studentId);
        if (student == null) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }

        int oldStatus = student.getEnrollmentStatus();
        if (oldStatus == newStatus) {return student;}

        if (!isAllowedTransition(oldStatus, newStatus)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "不允许该学籍状态变更");
        }

        LocalDateTime changeAt = LocalDateTime.ofInstant(clock.instant(), ZoneOffset.UTC);
        StudentStatusEvent event = new StudentStatusEvent(studentId, oldStatus, newStatus, reason,operatorUserId, changeAt);
        studentMapper.updateEnrollmentStatus(studentId, newStatus);
        studentStatusEventMapper.insert(event);

        student.setEnrollmentStatus(newStatus);
        return student;
    }
}
