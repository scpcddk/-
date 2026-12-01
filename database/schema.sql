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
