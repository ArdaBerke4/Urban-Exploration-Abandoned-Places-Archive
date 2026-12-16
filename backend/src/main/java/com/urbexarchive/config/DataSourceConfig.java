package com.urbexarchive.config;

import com.urbexarchive.logging.SqlQueryLoggingListener;
import com.zaxxer.hikari.HikariDataSource;
import net.ttddyy.dsproxy.support.ProxyDataSourceBuilder;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.autoconfigure.flyway.FlywayDataSource;
import org.springframework.boot.autoconfigure.jdbc.DataSourceProperties;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;

import javax.sql.DataSource;

@Configuration
public class DataSourceConfig {

    @Bean
    @Primary
    @ConfigurationProperties("spring.datasource")
    public DataSourceProperties dataSourceProperties() {
        return new DataSourceProperties();
    }

    /**
     * Raw HikariCP DataSource used directly by Flyway migrations and by
     * SqlQueryLoggingListener (independent connection / recursion-free).
     */
    @Bean("rawDataSource")
    @FlywayDataSource
    @ConfigurationProperties("spring.datasource.hikari")
    public HikariDataSource rawDataSource(DataSourceProperties properties) {
        return properties.initializeDataSourceBuilder()
                .type(HikariDataSource.class)
                .build();
    }

    /**
     * Primary application DataSource wrapped with datasource-proxy so every
     * application SQL query (SELECT, INSERT, UPDATE, DELETE) is logged to query_log.
     */
    @Bean("dataSource")
    @Primary
    public DataSource dataSource(
            @Qualifier("rawDataSource") DataSource rawDataSource,
            AppProperties appProperties
    ) {
        boolean enabled = appProperties.queryLogging() == null || appProperties.queryLogging().enabled();
        SqlQueryLoggingListener listener = new SqlQueryLoggingListener(rawDataSource, enabled);
        return ProxyDataSourceBuilder.create(rawDataSource)
                .name("urbex-archive-proxy-ds")
                .listener(listener)
                .build();
    }
}
