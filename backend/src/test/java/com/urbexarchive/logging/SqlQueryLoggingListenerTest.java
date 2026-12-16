package com.urbexarchive.logging;

import net.ttddyy.dsproxy.ExecutionInfo;
import net.ttddyy.dsproxy.QueryInfo;
import org.junit.jupiter.api.Test;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class SqlQueryLoggingListenerTest {

    @Test
    void logsApplicationQueriesAndSkipsQueryLogRecursion() throws Exception {
        DataSource rawDs = mock(DataSource.class);
        Connection conn = mock(Connection.class);
        PreparedStatement ps = mock(PreparedStatement.class);
        when(rawDs.getConnection()).thenReturn(conn);
        when(conn.prepareStatement(anyString())).thenReturn(ps);

        SqlQueryLoggingListener listener = new SqlQueryLoggingListener(rawDs, true);

        // Normal query should be logged
        listener.afterQuery(mock(ExecutionInfo.class), List.of(new QueryInfo("SELECT * FROM place WHERE place_id = ?")));
        verify(ps, times(1)).setString(eq(1), eq("SELECT * FROM place WHERE place_id = ?"));
        verify(ps, times(1)).executeUpdate();

        // Recursive query_log and flyway queries must be skipped
        listener.afterQuery(mock(ExecutionInfo.class), List.of(
                new QueryInfo("INSERT INTO query_log (sql_query, executed_at) VALUES (?, ?)"),
                new QueryInfo("SELECT * FROM flyway_schema_history"),
                new QueryInfo("SELECT 1")
        ));
        verify(ps, times(1)).executeUpdate();
    }

    @Test
    void doesNothingWhenDisabled() throws Exception {
        DataSource rawDs = mock(DataSource.class);
        SqlQueryLoggingListener listener = new SqlQueryLoggingListener(rawDs, false);
        listener.afterQuery(mock(ExecutionInfo.class), List.of(new QueryInfo("SELECT * FROM place")));
        verify(rawDs, never()).getConnection();
    }
}
