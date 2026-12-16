package com.example.studentcourse.account;

import java.util.Set;

public record LoginIdentity(Long userId, Set<String> roles, String activeRole) {

    public LoginIdentity {
        roles = Set.copyOf(roles);
    }
}