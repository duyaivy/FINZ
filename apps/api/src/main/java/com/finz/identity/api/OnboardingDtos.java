package com.finz.identity.api;

import com.finz.learning.api.LearningOverview;
import java.time.Instant;
import java.util.*;
import tools.jackson.databind.JsonNode;

public final class OnboardingDtos {
    private OnboardingDtos() {}

    /** Only business answers are accepted; the authenticated session supplies identity. */
    public record Save(Map<String,Object> answers, String onboardingVersion, JsonNode revision, String timezone, JsonNode confirm) {}

    public record FeatureFlags(boolean learningEnabled, boolean simulationEnabled, boolean reviewEnabled,
            boolean autoPace, boolean legacyQuiz) {}

    public record Snapshot(long profileRevision, String onboardingVersion, String ruleVersion, String timezone,
            String onboardingStatus, Map<String,Object> answers, List<String> goals, List<String> topicQueue,
            List<String> preferredLessonCodes, String ageGroup, String role, String moneySource, String selfLevel,
            String introductionStyle, String dailyTimeCode, String declaredPace, String effectivePace, String paceSource,
            Double mastery, int evidenceFamilyCount, long xpTotal, List<String> badges,
            List<LearningOverview.Progress> lessonProgress, FeatureFlags featureFlags, Instant updatedAt) {}
}
