package com.example.studentcourse.account;

import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

@Profile("mysql")
@Service
@RequiredArgsConstructor
public class AdminAccessService {

    private final AppUserMapper appUserMapper;

    public boolean canAccessAdmin(LoginIdentity loginIdentity) {
        if (loginIdentity == null || !"ADMIN".equals(loginIdentity.activeRole())) {
            return false;
        }

        Long userId = loginIdentity.userId();
        Integer status = appUserMapper.selectAccountStatusById(userId);
        if(!Integer.valueOf(1).equals(status)) {
            return false;
        }

        return appUserMapper.selectRolesByUserId(userId).contains("ADMIN");
    }
}
