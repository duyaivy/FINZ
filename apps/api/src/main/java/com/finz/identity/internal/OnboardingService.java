package com.finz.identity.internal;

import com.finz.identity.api.OnboardingDtos.*;
import com.finz.learning.api.LearningOverview;
import com.finz.shared.api.ApiFailure;
import java.sql.*;
import java.time.*;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

@Service
public class OnboardingService {
    private static final List<String> QUESTIONS = List.of("Q01","Q02","Q03","Q04","Q05","Q06");
    private static final List<String> AGES = List.of("under16","16_17","18_22","23_25","26_plus","unknown");
    private static final List<String> ROLES = List.of("student_school","student_uni","employed","freelance","other");
    private static final List<String> SOURCES = List.of("family","salary","side_job","mixed","none","unknown");
    private static final List<String> LEVELS = List.of("intro","basic","applied","advanced","unknown");
    private static final List<String> GOALS = List.of("budget","impulse","saving","debt","insurance","invest");
    private static final List<String> PACES = List.of("light","regular","regular","regular","flex");
    private static final List<String> TOPICS = List.of("T03","T05","T03","T01","T01","T03");
    private static final FeatureFlags FLAGS = new FeatureFlags(true,false,false,false,false);
    private final JdbcTemplate jdbc;
    private final LearningOverview learning;
    private final TransactionTemplate tx;
    private final Clock clock;
    private final JsonMapper json;
    public OnboardingService(JdbcTemplate jdbc, LearningOverview learning, TransactionTemplate tx, Clock clock, JsonMapper json) {
        this.jdbc=jdbc;this.learning=learning;this.tx=tx;this.clock=clock;this.json=json;
    }
    private record Profile(long revision, String version, String ruleVersion, String timezone,
            Map<String,Object> answers, String effectivePace, Instant completedAt, Instant updatedAt) {}

    public Snapshot read(UUID userId) {
        return tx.execute(status -> snapshot(userId,load(userId,false)));
    }
    public Snapshot save(UUID userId, Save request) {
        if (request == null || request.revision() == null || !request.revision().isIntegralNumber()
                || !request.revision().canConvertToLong() || request.revision().longValue() < 0
                || !"0.5".equals(request.onboardingVersion()) || request.confirm() == null || !request.confirm().isBoolean()) throw invalid();
        long revision = request.revision().longValue();
        boolean confirmed = request.confirm().booleanValue();
        var answers = validate(request.answers(),confirmed);
        return tx.execute(status -> {
            var old=load(userId,true);
            String timezone=request.timezone()==null?old.timezone():request.timezone();
            try { if (timezone.length()>64) throw invalid(); ZoneId.of(timezone); }
            catch (DateTimeException e) { throw invalid(); }
            // Completed profiles cannot be replaced by an incomplete draft.
            if (old.completedAt()!=null) validate(answers,true);
            boolean complete=old.completedAt()!=null || confirmed;
            boolean same=old.answers().equals(answers) && old.version().equals(request.onboardingVersion())
                    && old.timezone().equals(timezone) && (old.completedAt()!=null)==complete;
            if (revision>old.revision() || (!same && revision!=old.revision()))
                throw new ApiFailure(409,"STALE_REVISION");
            if (same) return snapshot(userId,old);
            String daily=code(answers,"Q06");
            var goals=goals(answers); var topics=topics(answers);
            var now=OffsetDateTime.ofInstant(clock.instant(),ZoneOffset.UTC);
            jdbc.update("""
                update users set onboarding_answers=?::jsonb, onboarding_version=?, learning_rule_version='0.4',
                  profile_revision=profile_revision+1, timezone=?, goal_codes=?::jsonb, preferred_topic_codes=?::jsonb,
                  daily_time_code=?, effective_pace=?,
                  pace_week_history=case when daily_time_code is distinct from ? then '[]'::jsonb else pace_week_history end,
                  onboarding_completed_at=case when ? then coalesce(onboarding_completed_at,?) else null end,
                  updated_at=? where id=?
                """,json.writeValueAsString(answers),request.onboardingVersion(),timezone,json.writeValueAsString(goals),
                    json.writeValueAsString(topics),daily,mapped(answers,"Q06",PACES),daily,complete,now,now,userId);
            return snapshot(userId,load(userId,false));
        });
    }
    private Profile load(UUID userId, boolean lock) {
        return jdbc.query("select profile_revision,onboarding_version,learning_rule_version,timezone,onboarding_answers,effective_pace,onboarding_completed_at,updated_at from users where id=?"+(lock?" for update":""),
                (rs,n)->new Profile(rs.getLong("profile_revision"),rs.getString("onboarding_version"),rs.getString("learning_rule_version"),
                    rs.getString("timezone"),json.readValue(rs.getString("onboarding_answers"),new TypeReference<Map<String,Object>>() {}),
                    rs.getString("effective_pace"),instant(rs,"onboarding_completed_at"),instant(rs,"updated_at")),userId)
                .stream().findFirst().orElseThrow(()->new ApiFailure(401,"INVALID_CREDENTIALS"));
    }
    private static Instant instant(ResultSet rs,String field) throws SQLException {
        var value=rs.getObject(field,OffsetDateTime.class);return value==null?null:value.toInstant();
    }
    private Snapshot snapshot(UUID userId, Profile profile) {
        var state=learning.read(userId);var a=profile.answers();var topics=topics(a);
        String level=code(a,"Q05");
        String introduction=level==null?null:switch(level) {
            case "A","E" -> "foundation_first";
            case "B" -> "example_then_explanation";
            default -> "example_first";
        };
        return new Snapshot(profile.revision(),profile.version(),profile.ruleVersion(),profile.timezone(),
                profile.completedAt()==null?"draft":"completed",a,goals(a),topics,
                topics.stream().map(t->t+"-B01").toList(),mapped(a,"Q01",AGES),mapped(a,"Q02",ROLES),mapped(a,"Q03",SOURCES),
                mapped(a,"Q05",LEVELS),introduction,code(a,"Q06"),mapped(a,"Q06",PACES),profile.effectivePace(),"declared",
                null,0,state.xpTotal(),List.of(),state.lessonProgress(),FLAGS,profile.updatedAt());
    }
    private static Map<String,Object> validate(Map<String,Object> input, boolean confirm) {
        if (input==null || input.keySet().stream().anyMatch(k->!QUESTIONS.contains(k))) throw invalid();
        var result=new LinkedHashMap<String,Object>();
        for (String question:QUESTIONS) {
            Object value=input.get(question);
            if (!input.containsKey(question)) {if(confirm) throw invalid();else continue;}
            if (question.equals("Q04")) {
                if (!(value instanceof List<?> list) || list.size()>2 || (confirm&&list.isEmpty())
                        || new HashSet<>(list).size()!=list.size()
                        || list.stream().anyMatch(v->!(v instanceof String s)||!s.matches("[A-F]"))) throw invalid();
                result.put(question,List.copyOf(list));
            } else {
                String allowed=question.equals("Q01")||question.equals("Q03")?"[A-F]":"[A-E]";
                if (!(value instanceof String s) || !s.matches(allowed)) throw invalid();
                result.put(question,value);
            }
        }
        return Collections.unmodifiableMap(result);
    }
    private static String code(Map<String,Object> answers,String question) {return (String)answers.get(question);}
    private static String mapped(Map<String,Object> answers,String question,List<String> values) {
        String code=code(answers,question);return code==null?null:values.get(code.charAt(0)-'A');
    }
    private static List<String> goals(Map<String,Object> answers) {
        Object value=answers.get("Q04");
        if (!(value instanceof List<?> list)) return List.of();
        return list.stream().map(c->GOALS.get(c.toString().charAt(0)-'A')).toList();
    }
    private static List<String> topics(Map<String,Object> answers) {
        Object value=answers.get("Q04");
        if (!(value instanceof List<?> list) || list.isEmpty()) return List.of("T01");
        var topics=new LinkedHashSet<String>();
        for (Object code:list) topics.add(TOPICS.get(code.toString().charAt(0)-'A'));
        topics.addAll(List.of("T01","T03","T05"));
        return List.copyOf(topics);
    }
    private static ApiFailure invalid() {return new ApiFailure(422,"INVALID_ONBOARDING");}
}
