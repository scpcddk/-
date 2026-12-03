-- 在已执行 schema.sql 的空测试库中运行一次
SET SESSION time_zone = '+00:00';
START TRANSACTION;

-- 基础档案
INSERT INTO major (major_code, major_name)
VALUES ('DEMO-CS', '计算机科学与技术');
SET @major_id = LAST_INSERT_ID();

INSERT INTO student (student_no, name, major_id, entry_year)
VALUES ('20260001', '示例学生', @major_id, 2026);
SET @student_id = LAST_INSERT_ID();

INSERT INTO teacher (teacher_no, name)
VALUES ('DEMO-T001', '示例教师');
SET @teacher_id = LAST_INSERT_ID();

-- 课程、学期和教学班
INSERT INTO course (course_code, course_name, credits)
VALUES ('DEMO-DB', '数据库原理', 1.5);
SET @course_id = LAST_INSERT_ID();

SET @semester_start = '2027-02-28';
INSERT INTO semester (semester_code, name, week1_start_date)
VALUES ('DEMO-2027-SPRING', '示例春季学期', @semester_start);
SET @semester_id = LAST_INSERT_ID();

INSERT INTO course_section (section_code, course_id, semester_id, teacher_id, capacity)
VALUES ('01', @course_id, @semester_id, @teacher_id, 20);
SET @section_id = LAST_INSERT_ID();

UPDATE course SET used_for_section = 1 WHERE id = @course_id;
UPDATE semester SET section_created_once = 1 WHERE id = @semester_id;

-- 周三第 3、4 节，安排在第 1、3、5 周
INSERT INTO section_meeting (section_id, day_of_week, start_slot, end_slot)
VALUES (@section_id, 3, 3, 5);
SET @meeting_id = LAST_INSERT_ID();

INSERT INTO meeting_week (meeting_id, week_no)
VALUES (@meeting_id, 1), (@meeting_id, 3), (@meeting_id, 5);

-- 学期从周日开始，第 1 周周三是学期首日加 3 天
UPDATE course_section
SET schedule_release_status = 1,
    first_class_date = DATE_ADD(@semester_start, INTERVAL 3 DAY)
WHERE id = @section_id;

-- 停用的示例账号使用随机值生成的测试哈希
SET @demo_hash = 'pbkdf2-sha256:600000:88462d2175e861ffd80e537070953d3a:5044bc9c837f7c8e2c0cd44bc27ee21994138bc92082b26bcd1a1c07b2f19bc3';

INSERT INTO app_user (username, password_hash, account_status)
VALUES ('demo-admin', @demo_hash, 2);
SET @admin_user_id = LAST_INSERT_ID();

INSERT INTO app_user (username, password_hash, student_id, account_status)
VALUES ('demo-student', @demo_hash, @student_id, 2);
SET @student_user_id = LAST_INSERT_ID();

INSERT INTO app_user (username, password_hash, teacher_id, account_status)
VALUES ('demo-teacher', @demo_hash, @teacher_id, 2);
SET @teacher_user_id = LAST_INSERT_ID();

INSERT INTO app_user_role (user_id, role_code)
VALUES (@admin_user_id, 'ADMIN'),
       (@student_user_id, 'STUDENT'),
       (@teacher_user_id, 'TEACHER');

INSERT INTO app_user_role_log (user_id, role_code, `action`, operator_id, reason)
VALUES (@admin_user_id, 'ADMIN', 'GRANT', NULL, '测试库初始化'),
       (@student_user_id, 'STUDENT', 'GRANT', NULL, '测试库初始化'),
       (@teacher_user_id, 'TEACHER', 'GRANT', NULL, '测试库初始化');

COMMIT;
