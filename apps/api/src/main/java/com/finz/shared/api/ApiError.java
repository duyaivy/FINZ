package com.finz.shared.api;

import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import org.slf4j.MDC;
import tools.jackson.databind.json.JsonMapper;

public record ApiError(String code, String message, String correlationId, List<FieldError> errors) {
    public record FieldError(String field, String code) {}
    private static final JsonMapper JSON = JsonMapper.builder().build();
    public static ApiError of(String code, List<FieldError> errors) {
        return new ApiError(code, "Request could not be completed", MDC.get("correlationId"), List.copyOf(errors));
    }
    /** Security filters and MVC use exactly the same response envelope. */
    public static void write(HttpServletResponse response, int status, String code) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json");
        response.setHeader("Cache-Control", "no-store");
        response.getWriter().write(JSON.writeValueAsString(of(code, List.of())));
    }
}
