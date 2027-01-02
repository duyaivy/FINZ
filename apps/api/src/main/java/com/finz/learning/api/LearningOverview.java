package com.finz.learning.api;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/** Read-only compatibility projection. Does not award XP or infer mastery from legacy quiz scores. */
@Service
public class LearningOverview {
    public record Progress(UUID lessonId, String lessonCode, int version, String status,
            int lastPositionSeconds, int watchedSeconds, Instant completedAt, BigDecimal latestScore, BigDecimal bestScore) {}
    public record State(long xpTotal, List<Progress> lessonProgress) {}
    private final JdbcTemplate jdbc;
    public LearningOverview(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    public State read(UUID userId) {
        var progress = jdbc.query("""
            select p.*, l.code, l.version,
              (select a.score from quiz_attempts a join quizzes q on q.id=a.quiz_id
                where a.user_id=p.user_id and q.lesson_id=p.lesson_id and a.status in ('submitted','evaluated')
                order by coalesce(a.submitted_at,a.evaluated_at,a.started_at) desc,a.id desc limit 1) as latest_score,
              (select max(a.score) from quiz_attempts a join quizzes q on q.id=a.quiz_id
                where a.user_id=p.user_id and q.lesson_id=p.lesson_id and a.status in ('submitted','evaluated')) as best_score
            from lesson_progress p join lessons l on l.id=p.lesson_id
            where p.user_id=? order by l.code,l.version,l.id
            """, (rs,n) -> {
                var completed = rs.getObject("completed_at",OffsetDateTime.class);
                return new Progress(rs.getObject("lesson_id",UUID.class),rs.getString("code"),rs.getInt("version"),
                        rs.getString("status"),rs.getInt("last_position_seconds"),rs.getInt("watched_seconds"),
                        completed == null ? null : completed.toInstant(),rs.getBigDecimal("latest_score"),rs.getBigDecimal("best_score"));
            }, userId);
        // Existing user_bees is the only persisted XP source on this baseline; no regrant/backfill.
        long xp = jdbc.queryForObject("select coalesce(sum(xp),0) from user_bees where user_id=?", Long.class,userId);
        return new State(xp,List.copyOf(progress));
    }
}
