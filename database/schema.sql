-- 请先在 MySQL 中选中项目数据库。CHECK 约束需要 MySQL 8.0.16 或更新版本。

CREATE TABLE major (
    id BIGINT NOT NULL AUTO_INCREMENT,
    major_code VARCHAR(32) NOT NULL,
    major_name VARCHAR(100) NOT NULL,
    status TINYINT NOT NULL DEFAULT 1 COMMENT '1=正常招生，2=暂停招生，3=已撤销',
    PRIMARY KEY (id),
    CONSTRAINT uk_major_code UNIQUE (major_code),
    CONSTRAINT chk_major_code_not_blank CHECK (CHAR_LENGTH(TRIM(major_code)) > 0),
    CONSTRAINT chk_major_name_not_blank CHECK (CHAR_LENGTH(TRIM(major_name)) > 0),
    CONSTRAINT chk_major_status CHECK (status IN (1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4;

CREATE TABLE student (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    student_no VARCHAR(8) NOT NULL,
    name VARCHAR(100) NOT NULL,
    major_id BIGINT NOT NULL,
    entry_year SMALLINT NOT NULL,
    enrollment_status TINYINT NOT NULL DEFAULT 1
        COMMENT '1=在读，2=毕业，3=休学，4=退学',
    CONSTRAINT uk_student_no UNIQUE (student_no),
    CONSTRAINT fk_student_major FOREIGN KEY (major_id)
        REFERENCES major(id) ON DELETE RESTRICT,
    CONSTRAINT chk_student_enrollment_status
        CHECK (enrollment_status IN (1, 2, 3, 4)),
    CONSTRAINT chk_student_no_format
        CHECK (student_no REGEXP '^[0-9]{8}$'),
    CONSTRAINT chk_student_no_entry_year
        CHECK (LEFT(student_no, 4) = CAST(entry_year AS CHAR)),
    CONSTRAINT chk_student_name_not_blank
        CHECK (CHAR_LENGTH(TRIM(name)) > 0)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4;

CREATE TABLE teacher (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    teacher_no VARCHAR(32) NOT NULL,
    name VARCHAR(100) NOT NULL,
    status TINYINT NOT NULL DEFAULT 1 COMMENT '1=启用，2=停用',
    CONSTRAINT uk_teacher_no UNIQUE (teacher_no),
    CONSTRAINT chk_teacher_no_not_blank CHECK (CHAR_LENGTH(TRIM(teacher_no)) > 0),
    CONSTRAINT chk_teacher_name_not_blank CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_teacher_status CHECK (status IN (1, 2))
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4;

CREATE TABLE course (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(32) NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    credits DECIMAL(3,1) NOT NULL,
    status TINYINT NOT NULL DEFAULT 1 COMMENT '1=启用，2=停用',
    used_for_section TINYINT NOT NULL DEFAULT 0 COMMENT '0=从未建班，1=曾经建班',

    CONSTRAINT uk_course_code UNIQUE (course_code),
    CONSTRAINT chk_course_code_not_blank CHECK (CHAR_LENGTH(TRIM(course_code)) > 0),
    CONSTRAINT chk_course_name_not_blank CHECK (CHAR_LENGTH(TRIM(course_name)) > 0),
    CONSTRAINT chk_course_credits CHECK (credits > 0 AND MOD(credits, 0.5) = 0),
    CONSTRAINT chk_course_status CHECK (status IN (1, 2)),
    CONSTRAINT chk_course_used_for_section CHECK (used_for_section IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4;

CREATE TABLE semester (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    semester_code VARCHAR(32) NOT NULL,
    name VARCHAR(100) NOT NULL,
    week1_start_date DATE NOT NULL,
    section_created_once TINYINT NOT NULL DEFAULT 0
        COMMENT '0=从未建班，1=曾经建班',

    CONSTRAINT uk_semester_code UNIQUE (semester_code),
    CONSTRAINT chk_semester_code_not_blank
        CHECK (CHAR_LENGTH(TRIM(semester_code)) > 0),
    CONSTRAINT chk_semester_name_not_blank
        CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_semester_week1_start_date
        CHECK (WEEKDAY(week1_start_date) = 6),
    CONSTRAINT chk_semester_section_created_once
        CHECK (section_created_once IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4;

CREATE TABLE course_section (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    section_code VARCHAR(32) NOT NULL,
    course_id BIGINT NOT NULL,
    semester_id BIGINT NOT NULL,
    teacher_id BIGINT NOT NULL,
    capacity INT NOT NULL,
    schedule_release_status TINYINT NOT NULL DEFAULT 0
        COMMENT '0=草稿，1=已发布',
    first_class_date DATE NULL,

    CONSTRAINT fk_course_section_course
        FOREIGN KEY (course_id) REFERENCES course(id) ON DELETE RESTRICT,
    CONSTRAINT fk_course_section_semester
        FOREIGN KEY (semester_id) REFERENCES semester(id) ON DELETE RESTRICT,
    CONSTRAINT fk_course_section_teacher
        FOREIGN KEY (teacher_id) REFERENCES teacher(id) ON DELETE RESTRICT,

    CONSTRAINT uk_section_semester_course_code
        UNIQUE (semester_id, course_id, section_code),
    CONSTRAINT chk_course_section_capacity
        CHECK (capacity > 0 AND MOD(capacity, 2) = 0),
    CONSTRAINT chk_course_section_status
        CHECK (schedule_release_status IN (0, 1)),
    CONSTRAINT chk_course_section_first_class_date
        CHECK (schedule_release_status = 0 OR first_class_date IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4;

-- 1. 系统登录账号表
CREATE TABLE `app_user` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '账号主键ID',
  `username` VARCHAR(64) NOT NULL COMMENT '登录账号(学号/工号/管理员账号)',
  `password_hash` VARCHAR(255) NOT NULL COMMENT '密码哈希值',
  `student_id` BIGINT DEFAULT NULL COMMENT '关联学生档案ID(纯管理员或教师为NULL)',
  `teacher_id` BIGINT DEFAULT NULL COMMENT '关联教师档案ID(纯管理员或学生为NULL)',
  `account_status` TINYINT NOT NULL DEFAULT 1 COMMENT '账号状态: 1启用 2停用',
  `last_login_at` DATETIME(6) DEFAULT NULL COMMENT '最后登录时间(UTC)',
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间(UTC)',
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '更新时间(UTC)',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_app_user_username` (`username`),
  UNIQUE KEY `uk_app_user_student_id` (`student_id`),
  UNIQUE KEY `uk_app_user_teacher_id` (`teacher_id`),
  CONSTRAINT `fk_app_user_student` FOREIGN KEY (`student_id`) REFERENCES `student` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_app_user_teacher` FOREIGN KEY (`teacher_id`) REFERENCES `teacher` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_app_user_username_not_blank` CHECK (CHAR_LENGTH(TRIM(`username`)) > 0),
  CONSTRAINT `chk_app_user_single_profile` CHECK (`student_id` IS NULL OR `teacher_id` IS NULL),
  CONSTRAINT `chk_app_user_account_status` CHECK (`account_status` IN (1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统登录账号表';

-- 2. 账号当前有效角色授权表
CREATE TABLE `app_user_role` (
  `user_id` BIGINT NOT NULL COMMENT '账号ID',
  `role_code` VARCHAR(16) NOT NULL COMMENT '角色代码: STUDENT/TEACHER/ADMIN',
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '当前授权生效时间(UTC)',
  PRIMARY KEY (`user_id`, `role_code`),
  CONSTRAINT `fk_app_user_role_user` FOREIGN KEY (`user_id`) REFERENCES `app_user` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_app_user_role_code` CHECK (CAST(`role_code` AS BINARY) IN ('STUDENT', 'TEACHER', 'ADMIN'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='账号当前有效角色表';

-- 3. 账号角色授权变更流水表
CREATE TABLE `app_user_role_log` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '流水主键ID',
  `user_id` BIGINT NOT NULL COMMENT '被变更角色的账号ID',
  `role_code` VARCHAR(16) NOT NULL COMMENT '角色代码: STUDENT/TEACHER/ADMIN',
  `action` VARCHAR(16) NOT NULL COMMENT '变更动作: GRANT/REVOKE',
  `operator_id` BIGINT DEFAULT NULL COMMENT '操作人账号ID(系统初始化脚本为NULL)',
  `operated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '操作时间(UTC)',
  `reason` VARCHAR(255) NOT NULL COMMENT '授权或撤销原因(必填且非空白)',
  PRIMARY KEY (`id`),
  KEY `idx_role_log_user_operated` (`user_id`, `operated_at`),
  KEY `idx_role_log_operator` (`operator_id`),
  CONSTRAINT `fk_role_log_user` FOREIGN KEY (`user_id`) REFERENCES `app_user` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_role_log_operator` FOREIGN KEY (`operator_id`) REFERENCES `app_user` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_role_log_role_code` CHECK (CAST(`role_code` AS BINARY) IN ('STUDENT', 'TEACHER', 'ADMIN')),
  CONSTRAINT `chk_role_log_action` CHECK (CAST(`action` AS BINARY) IN ('GRANT', 'REVOKE')),
  CONSTRAINT `chk_role_log_reason_not_blank` CHECK (CHAR_LENGTH(TRIM(`reason`)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='账号角色授权审计流水表';

CREATE TABLE student_status_event (
    id BIGINT NOT NULL AUTO_INCREMENT,
    student_id BIGINT NOT NULL,
    old_status TINYINT NOT NULL,
    new_status TINYINT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    operator_user_id BIGINT NOT NULL,
    changed_at DATETIME(6) NOT NULL,

    PRIMARY KEY (id),
    KEY idx_student_status_event_history (student_id, changed_at, id),

    CONSTRAINT fk_student_status_event_student
        FOREIGN KEY (student_id) REFERENCES student (id) ON DELETE RESTRICT,
    CONSTRAINT fk_student_status_event_app_user
        FOREIGN KEY (operator_user_id) REFERENCES app_user (id) ON DELETE RESTRICT,
    CONSTRAINT chk_student_status_event_status_range
        CHECK (old_status IN (1, 2, 3, 4) AND new_status IN (1, 2, 3, 4)),
    CONSTRAINT chk_student_status_event_status_changed
        CHECK (old_status <> new_status),
    CONSTRAINT chk_student_status_event_reason_not_blank
        CHECK (CHAR_LENGTH(TRIM(reason)) > 0)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4;

CREATE TABLE `section_meeting` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '上课时段主键ID',
  `section_id` BIGINT NOT NULL COMMENT '所属教学班ID',
  `day_of_week` TINYINT NOT NULL COMMENT '星期: 1周一 ~ 7周日',
  `start_slot` SMALLINT NOT NULL COMMENT '开始节次(含, 从1开始)',
  `end_slot` SMALLINT NOT NULL COMMENT '结束节次(不含, 左闭右开)',
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间(UTC)',
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '更新时间(UTC)',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_section_meeting_slot` (`section_id`, `day_of_week`, `start_slot`, `end_slot`),
  CONSTRAINT `fk_section_meeting_section` FOREIGN KEY (`section_id`) REFERENCES `course_section` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_section_meeting_day` CHECK (`day_of_week` BETWEEN 1 AND 7),
  CONSTRAINT `chk_section_meeting_slots` CHECK (`start_slot` > 0 AND `end_slot` > `start_slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='教学班上课时段表';

CREATE TABLE `meeting_week` (
  `meeting_id` BIGINT NOT NULL COMMENT '上课时段ID',
  `week_no` TINYINT NOT NULL COMMENT '教学周次: 1~18',
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间(UTC)',
  PRIMARY KEY (`meeting_id`, `week_no`),
  CONSTRAINT `fk_meeting_week_meeting` FOREIGN KEY (`meeting_id`) REFERENCES `section_meeting` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_meeting_week_no` CHECK (`week_no` BETWEEN 1 AND 18)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='上课时段授课周次表';
