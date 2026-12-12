-- 预期：当前库是独立测试库，表数为 12
SELECT DATABASE() AS database_name, COUNT(*) AS table_count
FROM information_schema.tables
WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE';

-- 预期：数据库原理 01 班，首次上课日 2027-03-03，授课周 1,3,5
SELECT c.course_name, cs.section_code, t.name AS teacher_name,
       cs.first_class_date,
       GROUP_CONCAT(mw.week_no ORDER BY mw.week_no) AS teaching_weeks
FROM course_section cs
JOIN course c ON c.id = cs.course_id
JOIN semester sem ON sem.id = cs.semester_id
JOIN teacher t ON t.id = cs.teacher_id
JOIN section_meeting sm ON sm.section_id = cs.id
JOIN meeting_week mw ON mw.meeting_id = sm.id
WHERE sem.semester_code = 'DEMO-2027-SPRING' AND c.course_code = 'DEMO-DB'
GROUP BY cs.id, sm.id, c.course_name, cs.section_code, t.name, cs.first_class_date;

-- 预期：三种角色各一行，均有 GRANT 流水，初始化操作者为 NULL
SELECT u.username, r.role_code, h.`action`, h.operator_id
FROM app_user u
JOIN app_user_role r ON r.user_id = u.id
JOIN app_user_role_log h ON h.user_id = u.id AND h.role_code = r.role_code
WHERE u.username IN ('demo-admin', 'demo-student', 'demo-teacher')
ORDER BY u.username;

SET @check_meeting_id = (
    SELECT sm.id
    FROM section_meeting sm
    JOIN course_section cs ON cs.id = sm.section_id
    JOIN course c ON c.id = cs.course_id
    JOIN semester sem ON sem.id = cs.semester_id
    WHERE c.course_code = 'DEMO-DB' AND sem.semester_code = 'DEMO-2027-SPRING'
      AND cs.section_code = '01' AND sm.day_of_week = 3
      AND sm.start_slot = 3 AND sm.end_slot = 5
);

SET SESSION time_zone = '+00:00';
START TRANSACTION;

-- 预期 1062：第 3 周已经存在，联合主键拒绝重复
INSERT INTO meeting_week (meeting_id, week_no) VALUES (@check_meeting_id, 3);

-- 预期 3819：第 19 周超出普通授课周范围
INSERT INTO meeting_week (meeting_id, week_no) VALUES (@check_meeting_id, 19);

-- 预期 1452：新测试库里没有 ID 为 -1 的时段
INSERT INTO meeting_week (meeting_id, week_no) VALUES (-1, 1);

ROLLBACK;

-- 预期仍为 1,3,5
SELECT week_no
FROM meeting_week
WHERE meeting_id = @check_meeting_id
ORDER BY week_no;
