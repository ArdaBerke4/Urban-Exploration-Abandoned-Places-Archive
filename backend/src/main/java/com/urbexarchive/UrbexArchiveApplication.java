package com.urbexarchive;

import com.urbexarchive.config.AppProperties;
import com.urbexarchive.config.ImporterProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;

@SpringBootApplication
@EnableConfigurationProperties({AppProperties.class, ImporterProperties.class})
public class UrbexArchiveApplication {

    public static void main(String[] args) {
        SpringApplication.run(UrbexArchiveApplication.class, args);
    }
}
