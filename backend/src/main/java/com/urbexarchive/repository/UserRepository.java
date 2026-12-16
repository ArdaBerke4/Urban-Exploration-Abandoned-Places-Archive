package com.urbexarchive.repository;

import com.urbexarchive.dto.AuthDtos;
import com.urbexarchive.dto.UserDtos;
import com.urbexarchive.security.UserPrincipal;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

@Repository
public class UserRepository {

    private final NamedParameterJdbcTemplate jdbc;

    public UserRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public Optional<UserPrincipal> findPrincipalByUsername(String username) {
        String sql = """
                SELECT user_id, organization_id, username, email, password_hash
                  FROM users
                 WHERE username = :username
                """;
        List<Map<String, Object>> rows = jdbc.queryForList(sql, Map.of("username", username));
        if (rows.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(toPrincipal(rows.get(0)));
    }

    public Optional<UserPrincipal> findPrincipalByUsernameOrEmail(String usernameOrEmail) {
        String sql = """
                SELECT user_id, organization_id, username, email, password_hash
                  FROM users
                 WHERE username = :identifier OR lower(email) = lower(:identifier)
                """;
        List<Map<String, Object>> rows = jdbc.queryForList(sql, Map.of("identifier", usernameOrEmail));
        if (rows.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(toPrincipal(rows.get(0)));
    }

    public Optional<AuthDtos.UserProfileResponse> findProfileById(Integer userId) {
        String sql = """
                SELECT user_id, organization_id, username, email, registration_date
                  FROM users
                 WHERE user_id = :userId
                """;
        List<Map<String, Object>> rows = jdbc.queryForList(sql, Map.of("userId", userId));
        if (rows.isEmpty()) {
            return Optional.empty();
        }
        Map<String, Object> row = rows.get(0);
        Set<String> roles = findRoleNamesByUserId(userId);
        Timestamp regTs = (Timestamp) row.get("registration_date");
        return Optional.of(new AuthDtos.UserProfileResponse(
                (Integer) row.get("user_id"),
                (String) row.get("username"),
                (String) row.get("email"),
                (Integer) row.get("organization_id"),
                regTs != null ? regTs.toLocalDateTime() : null,
                roles
        ));
    }

    public boolean existsById(Integer userId) {
        Integer count = jdbc.queryForObject(
                "SELECT COUNT(*) FROM users WHERE user_id = :userId",
                Map.of("userId", userId),
                Integer.class
        );
        return count != null && count > 0;
    }

    public Integer insertUser(String username, String email, String passwordHash) {
        String sql = """
                INSERT INTO users (username, email, password_hash)
                VALUES (:username, :email, :passwordHash)
                RETURNING user_id
                """;
        return jdbc.queryForObject(
                sql,
                new MapSqlParameterSource()
                        .addValue("username", username)
                        .addValue("email", email)
                        .addValue("passwordHash", passwordHash),
                Integer.class
        );
    }

    public Optional<Integer> findRoleIdByName(String roleName) {
        List<Integer> ids = jdbc.query(
                "SELECT role_id FROM role WHERE role_name = :roleName",
                Map.of("roleName", roleName),
                (rs, rowNum) -> rs.getInt("role_id")
        );
        return ids.stream().findFirst();
    }

    public boolean roleExists(Integer roleId) {
        Integer count = jdbc.queryForObject(
                "SELECT COUNT(*) FROM role WHERE role_id = :roleId",
                Map.of("roleId", roleId),
                Integer.class
        );
        return count != null && count > 0;
    }

    public void assignRole(Integer userId, Integer roleId) {
        String sql = """
                INSERT INTO user_role (user_id, role_id)
                VALUES (:userId, :roleId)
                ON CONFLICT (user_id, role_id) DO NOTHING
                """;
        jdbc.update(sql, Map.of("userId", userId, "roleId", roleId));
    }

    public int removeRole(Integer userId, Integer roleId) {
        return jdbc.update(
                "DELETE FROM user_role WHERE user_id = :userId AND role_id = :roleId",
                Map.of("userId", userId, "roleId", roleId)
        );
    }

    public int countRolesByUserId(Integer userId) {
        Integer count = jdbc.queryForObject(
                "SELECT COUNT(*) FROM user_role WHERE user_id = :userId",
                Map.of("userId", userId),
                Integer.class
        );
        return count != null ? count : 0;
    }

    public Set<String> findRoleNamesByUserId(Integer userId) {
        String sql = """
                SELECT r.role_name
                  FROM user_role ur
                  JOIN role r ON r.role_id = ur.role_id
                 WHERE ur.user_id = :userId
                 ORDER BY r.role_id
                """;
        List<String> roles = jdbc.query(sql, Map.of("userId", userId), (rs, rowNum) -> rs.getString("role_name"));
        return new LinkedHashSet<>(roles);
    }

    public List<UserDtos.RoleResponse> findAllRoles() {
        String sql = "SELECT role_id, role_name, description FROM role ORDER BY role_id";
        return jdbc.query(sql, Map.of(), (rs, rowNum) -> new UserDtos.RoleResponse(
                rs.getInt("role_id"),
                rs.getString("role_name"),
                rs.getString("description")
        ));
    }

    public List<UserDtos.UserSummaryResponse> findAllUsers() {
        String sql = """
                SELECT u.user_id, u.username, u.email, u.organization_id,
                       o.organization_name, u.registration_date
                  FROM users u
                  LEFT JOIN organization o ON o.organization_id = u.organization_id
                 ORDER BY u.user_id ASC
                """;
        return jdbc.query(sql, Map.of(), (rs, rowNum) -> {
            int uid = rs.getInt("user_id");
            Integer orgId = rs.getObject("organization_id", Integer.class);
            Timestamp regTs = rs.getTimestamp("registration_date");
            LocalDateTime regDate = regTs != null ? regTs.toLocalDateTime() : null;
            return new UserDtos.UserSummaryResponse(
                    uid,
                    rs.getString("username"),
                    rs.getString("email"),
                    orgId,
                    rs.getString("organization_name"),
                    regDate,
                    findRoleNamesByUserId(uid)
            );
        });
    }

    public void updateOrganizationAffiliation(Integer userId, Integer organizationId) {
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("userId", userId)
                .addValue("organizationId", organizationId);
        jdbc.update("UPDATE users SET organization_id = :organizationId WHERE user_id = :userId", params);
    }

    private UserPrincipal toPrincipal(Map<String, Object> row) {
        Integer userId = (Integer) row.get("user_id");
        Set<String> roles = findRoleNamesByUserId(userId);
        return new UserPrincipal(
                userId,
                (String) row.get("username"),
                (String) row.get("email"),
                (String) row.get("password_hash"),
                (Integer) row.get("organization_id"),
                roles
        );
    }
}
