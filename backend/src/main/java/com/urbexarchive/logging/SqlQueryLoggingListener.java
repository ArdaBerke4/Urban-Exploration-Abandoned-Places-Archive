package com.urbexarchive.logging;

import net.ttddyy.dsproxy.ExecutionInfo;
import net.ttddyy.dsproxy.QueryInfo;
import net.ttddyy.dsproxy.listener.QueryExecutionListener;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Locale;

/**
 * Intercepts every application SQL statement executed through the proxied DataSource
 * and persists the parameterized SQL text and execution timestamp into query_log
 * using an independent connection from the raw (unproxied) DataSource.
 *
 * Security note: Only the parameterized SQL template is recorded (never bound values),
 * ensuring credentials, password hashes, and personal data are never leaked into query_log.
 */
public class SqlQueryLoggingListener implements QueryExecutionListener {

    private static final Logger log = LoggerFactory.getLogger(SqlQueryLoggingListener.class);
    private static final String INSERT_LOG_SQL =
            "INSERT INTO query_log (sql_query, executed_at) VALUES (?, ?)";

    private final DataSource rawDataSource;
    private final boolean enabled;

    public SqlQueryLoggingListener(DataSource rawDataSource, boolean enabled) {
        this.rawDataSource = rawDataSource;
        this.enabled = enabled;
    }

    @Override
    public void beforeQuery(ExecutionInfo execInfo, List<QueryInfo> queryInfoList) {
        // No-op before execution
    }

    @Override
    public void afterQuery(ExecutionInfo execInfo, List<QueryInfo> queryInfoList) {
        if (!enabled || queryInfoList == null || queryInfoList.isEmpty()) {
            return;
        }

        Timestamp now = Timestamp.from(Instant.now());
        for (QueryInfo queryInfo : queryInfoList) {
            String sql = queryInfo.getQuery();
            if (shouldSkip(sql)) {
                continue;
            }
            persistLog(sql.trim(), now);
        }
    }

    private boolean shouldSkip(String sql) {
        if (sql == null || sql.isBlank()) {
            return true;
        }
        String normalized = sql.trim().toLowerCase(Locale.ROOT);
        // Recursion guard: never log statements targeting query_log or internal Flyway/pool checks
        if (normalized.contains("query_log") || normalized.contains("flyway_schema_history")) {
            return true;
        }
        return normalized.equals("select 1") || normalized.equals("select 1;");
    }

    private void persistLog(String sql, Timestamp executedAt) {
        try (Connection conn = rawDataSource.getConnection();
             PreparedStatement ps = conn.prepareStatement(INSERT_LOG_SQL)) {
            ps.setString(1, sql);
            ps.setTimestamp(2, executedAt);
            ps.executeUpdate();
        } catch (Exception ex) {
            // Never break a business operation if audit logging transiently fails
            log.warn("Failed to persist SQL query log entry: {}", ex.getMessage());
        }
    }
}
