package com.finz.identity;

import static org.assertj.core.api.Assertions.*;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest @ActiveProfiles({"test","demo"})
class DemoSeedTests {
    @Autowired JdbcTemplate jdbc;
    @Test void seedsPublicLearningExampleWithValidJsonAndRelationships() {
        assertThat(jdbc.queryForObject("select count(*) from topics t join lessons l on l.topic_id=t.id join quizzes q on q.lesson_id=l.id join questions x on x.quiz_id=q.id where t.code='demo-saving' and l.status='published' and q.status='published' and x.options @> '[{\"id\":\"A\"}]'::jsonb",Integer.class)).isEqualTo(1);
    }
}
