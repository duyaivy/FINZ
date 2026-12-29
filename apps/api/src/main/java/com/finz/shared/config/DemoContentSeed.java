package com.finz.shared.config;

import javax.sql.DataSource;
import org.springframework.boot.*;
import org.springframework.context.annotation.Profile;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

@Component
@Profile("demo")
class DemoContentSeed implements ApplicationRunner {
    private final DataSource source;
    private final TransactionTemplate transactions;
    DemoContentSeed(DataSource source, TransactionTemplate transactions) { this.source=source;this.transactions=transactions; }
    @Override public void run(ApplicationArguments args) {
        transactions.executeWithoutResult(status->new ResourceDatabasePopulator(new ClassPathResource("db/demo/seed.sql")).execute(source));
    }
}
