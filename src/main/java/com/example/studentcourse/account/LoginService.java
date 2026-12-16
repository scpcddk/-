package com.example.studentcourse.account;

import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Set;

@Profile("mysql")
@Service
@RequiredArgsConstructor
public class LoginService{

    private final AppUserMapper appUserMapper;
    private final PasswordEncoder passwordEncoder;

    public Long verifyCredentials(String username, String rawPassword) {
        AppUser user = appUserMapper.selectByUsername(username);
        if (user == null || !Integer.valueOf(1).equals(user.getAccountStatus())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED,"登录失败");
        }
        if(!passwordEncoder.matches(rawPassword,user.getPasswordHash())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "登录失败");
        }
        return user.getId();
    }

    public LoginIdentity authenticate(String username, String rawPassword) {
        Long userId = verifyCredentials(username,rawPassword);
        Set<String> roles = appUserMapper.selectRolesByUserId(userId);

        String activeRole;
        if(roles.size() == 1) {
            activeRole = roles.iterator().next();
        } else if (roles.equals(Set.of("TEACHER", "ADMIN"))) {
            activeRole = "TEACHER";
        } else {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "账号角色不可用");
        }

        return new LoginIdentity(userId, roles, activeRole);
    }
}
