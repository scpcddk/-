package com.example.studentcourse;

import com.example.studentcourse.account.AppUser;
import com.example.studentcourse.account.AppUserMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@ActiveProfiles("mysql")
class AppUserMapperTest {

    @Autowired
    private AppUserMapper appUserMapper;

    @Autowired
    private JdbcTemplate jdbc;

    @BeforeEach
    void verifyTestDatabase() {
        assertEquals("course_selection_test",
                jdbc.queryForObject("SELECT DATABASE()", String.class));
    }

    @Test
    void mapsAccountFields() {
        AppUser user = appUserMapper.selectByUsername("demo-student");

        assertNotNull(user);
        assertNotNull(user.getId());
        assertEquals("demo-student", user.getUsername());
        assertTrue(user.getPasswordHash() != null && !user.getPasswordHash().isBlank());
        assertNotNull(user.getStudentId());
        assertNull(user.getTeacherId());
        assertEquals(2, user.getAccountStatus());
    }

    @Test
    void loadsRolesForAccount() {
        AppUser user = appUserMapper.selectByUsername("demo-admin");

        assertNotNull(user);
        assertEquals(Set.of("ADMIN"), appUserMapper.selectRolesByUserId(user.getId()));
    }

    @Test
    void returnsNullForMissingAccount() {
        assertNull(appUserMapper.selectByUsername("__missing_app_user_mapper_test__"));
    }
}