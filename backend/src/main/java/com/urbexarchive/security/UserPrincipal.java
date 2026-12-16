package com.urbexarchive.security;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;
import java.util.Locale;
import java.util.Set;

public class UserPrincipal implements UserDetails {

    private final Integer userId;
    private final String username;
    private final String email;
    private final String passwordHash;
    private final Integer organizationId;
    private final Set<String> roleNames;
    private final List<GrantedAuthority> authorities;

    public UserPrincipal(
            Integer userId,
            String username,
            String email,
            String passwordHash,
            Integer organizationId,
            Set<String> roleNames
    ) {
        this.userId = userId;
        this.username = username;
        this.email = email;
        this.passwordHash = passwordHash;
        this.organizationId = organizationId;
        this.roleNames = Set.copyOf(roleNames);
        this.authorities = roleNames.stream()
                .map(UserPrincipal::toAuthority)
                .map(SimpleGrantedAuthority::new)
                .map(GrantedAuthority.class::cast)
                .toList();
    }

    /**
     * Converts a database role_name (e.g. "Organization Representative")
     * into a Spring Security authority ("ROLE_ORGANIZATION_REPRESENTATIVE").
     */
    public static String toAuthority(String roleName) {
        return "ROLE_" + roleName.trim().toUpperCase(Locale.ROOT).replace(' ', '_');
    }

    public Integer getUserId() {
        return userId;
    }

    public String getEmail() {
        return email;
    }

    public Integer getOrganizationId() {
        return organizationId;
    }

    public Set<String> getRoleNames() {
        return roleNames;
    }

    public boolean hasRole(String roleName) {
        String expected = toAuthority(roleName);
        return authorities.stream().anyMatch(a -> a.getAuthority().equals(expected));
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return authorities;
    }

    @Override
    public String getPassword() {
        return passwordHash;
    }

    @Override
    public String getUsername() {
        return username;
    }
}
