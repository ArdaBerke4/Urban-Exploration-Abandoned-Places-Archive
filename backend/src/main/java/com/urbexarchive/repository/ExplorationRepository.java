package com.urbexarchive.repository;

import com.urbexarchive.dto.ExplorationDtos;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Date;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class ExplorationRepository {

    private final NamedParameterJdbcTemplate jdbc;

    public ExplorationRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public Integer insertExploration(Integer placeId, Integer leaderId, LocalDate explorationDate, String purpose, String notes) {
        String sql = """
                INSERT INTO exploration (place_id, leader_id, exploration_date, purpose, notes)
                VALUES (:placeId, :leaderId, :explorationDate, :purpose, :notes)
                RETURNING exploration_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("placeId", placeId)
                .addValue("leaderId", leaderId)
                .addValue("explorationDate", Date.valueOf(explorationDate))
                .addValue("purpose", purpose)
                .addValue("notes", notes);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public void addParticipant(Integer explorationId, Integer userId) {
        jdbc.update(
                """
                INSERT INTO exploration_participant (exploration_id, user_id)
                VALUES (:explorationId, :userId)
                ON CONFLICT (exploration_id, user_id) DO NOTHING
                """,
                Map.of("explorationId", explorationId, "userId", userId)
        );
    }

    public int removeParticipant(Integer explorationId, Integer userId) {
        // Trigger trg_exploration_participant_keep_leader blocks removing the active leader (C-7)
        return jdbc.update(
                "DELETE FROM exploration_participant WHERE exploration_id = :explorationId AND user_id = :userId",
                Map.of("explorationId", explorationId, "userId", userId)
        );
    }

    public Optional<ExplorationDtos.ExplorationResponse> findById(Integer explorationId) {
        String sql = """
                SELECT e.exploration_id, e.place_id, p.name AS place_name,
                       e.leader_id, u.username AS leader_username,
                       e.exploration_date, e.purpose, e.notes
                  FROM exploration e
                  JOIN place p ON p.place_id = e.place_id
                  JOIN users u ON u.user_id  = e.leader_id
                 WHERE e.exploration_id = :explorationId
                """;
        List<ExplorationDtos.ExplorationResponse> rows = jdbc.query(sql, Map.of("explorationId", explorationId),
                (rs, rowNum) -> {
                    int id = rs.getInt("exploration_id");
                    return new ExplorationDtos.ExplorationResponse(
                            id,
                            rs.getInt("place_id"),
                            rs.getString("place_name"),
                            rs.getInt("leader_id"),
                            rs.getString("leader_username"),
                            rs.getDate("exploration_date").toLocalDate(),
                            rs.getString("purpose"),
                            rs.getString("notes"),
                            findParticipants(id)
                    );
                });
        return rows.stream().findFirst();
    }

    public List<ExplorationDtos.ExplorationResponse> findByPlaceId(Integer placeId) {
        String sql = """
                SELECT e.exploration_id, e.place_id, p.name AS place_name,
                       e.leader_id, u.username AS leader_username,
                       e.exploration_date, e.purpose, e.notes
                  FROM exploration e
                  JOIN place p ON p.place_id = e.place_id
                  JOIN users u ON u.user_id  = e.leader_id
                 WHERE e.place_id = :placeId
                 ORDER BY e.exploration_date DESC, e.exploration_id DESC
                """;
        return jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) -> {
            int id = rs.getInt("exploration_id");
            return new ExplorationDtos.ExplorationResponse(
                    id,
                    rs.getInt("place_id"),
                    rs.getString("place_name"),
                    rs.getInt("leader_id"),
                    rs.getString("leader_username"),
                    rs.getDate("exploration_date").toLocalDate(),
                    rs.getString("purpose"),
                    rs.getString("notes"),
                    findParticipants(id)
            );
        });
    }

    public List<ExplorationDtos.ExplorationResponse> findByUserId(Integer userId) {
        String sql = """
                SELECT DISTINCT e.exploration_id, e.place_id, p.name AS place_name,
                       e.leader_id, u.username AS leader_username,
                       e.exploration_date, e.purpose, e.notes
                  FROM exploration e
                  JOIN place p ON p.place_id = e.place_id
                  JOIN users u ON u.user_id  = e.leader_id
                  LEFT JOIN exploration_participant ep ON ep.exploration_id = e.exploration_id
                 WHERE e.leader_id = :userId OR ep.user_id = :userId
                 ORDER BY e.exploration_date DESC, e.exploration_id DESC
                """;
        return jdbc.query(sql, Map.of("userId", userId), (rs, rowNum) -> {
            int id = rs.getInt("exploration_id");
            return new ExplorationDtos.ExplorationResponse(
                    id,
                    rs.getInt("place_id"),
                    rs.getString("place_name"),
                    rs.getInt("leader_id"),
                    rs.getString("leader_username"),
                    rs.getDate("exploration_date").toLocalDate(),
                    rs.getString("purpose"),
                    rs.getString("notes"),
                    findParticipants(id)
            );
        });
    }

    public List<ExplorationDtos.ParticipantSummary> findParticipants(Integer explorationId) {
        String sql = """
                SELECT u.user_id, u.username
                  FROM exploration_participant ep
                  JOIN users u ON u.user_id = ep.user_id
                 WHERE ep.exploration_id = :explorationId
                 ORDER BY u.username
                """;
        return jdbc.query(sql, Map.of("explorationId", explorationId), (rs, rowNum) ->
                new ExplorationDtos.ParticipantSummary(rs.getInt("user_id"), rs.getString("username")));
    }
}
