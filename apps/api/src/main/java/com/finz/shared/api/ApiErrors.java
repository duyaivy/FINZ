package com.finz.shared.api;

import jakarta.validation.ConstraintViolationException;
import java.util.List;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.*;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.mail.MailException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.HandlerMethodValidationException;
import org.springframework.web.servlet.resource.NoResourceFoundException;

@RestControllerAdvice
public class ApiErrors {
    @ExceptionHandler(ApiFailure.class)
    ResponseEntity<ApiError> domain(ApiFailure e) { return error(e.status(), e.code(), List.of()); }
    @ExceptionHandler(MethodArgumentNotValidException.class)
    ResponseEntity<ApiError> validation(MethodArgumentNotValidException e) {
        var errors = e.getBindingResult().getFieldErrors().stream()
                .map(f -> new ApiError.FieldError(f.getField(), "INVALID_VALUE")).distinct().toList();
        return error(400, "INVALID_REQUEST", errors);
    }
    @ExceptionHandler({HttpMessageNotReadableException.class, ConstraintViolationException.class, org.springframework.beans.TypeMismatchException.class})
    ResponseEntity<ApiError> invalid(Exception e) { return error(400, "INVALID_REQUEST", List.of()); }
    @ExceptionHandler(HandlerMethodValidationException.class)
    ResponseEntity<ApiError> methodValidation(HandlerMethodValidationException e) {
        return e.isForReturnValue() ? error(500, "INTERNAL_ERROR", List.of()) : error(400, "INVALID_REQUEST", List.of());
    }
    @ExceptionHandler(AuthenticationException.class)
    ResponseEntity<ApiError> unauthorized(Exception e) { return error(401, "INVALID_CREDENTIALS", List.of()); }
    @ExceptionHandler(AccessDeniedException.class)
    ResponseEntity<ApiError> forbidden(Exception e) { return error(403, "FORBIDDEN", List.of()); }
    @ExceptionHandler(DataIntegrityViolationException.class)
    ResponseEntity<ApiError> conflict(Exception e) { return error(409, "CONFLICT", List.of()); }
    @ExceptionHandler(MailException.class)
    ResponseEntity<ApiError> unavailable(Exception e) { return error(503, "SERVICE_UNAVAILABLE", List.of()); }
    @ExceptionHandler(NoResourceFoundException.class)
    ResponseEntity<ApiError> missing(Exception e) { return error(404, "NOT_FOUND", List.of()); }
    @ExceptionHandler(Exception.class)
    ResponseEntity<ApiError> server(Exception e) {
        if (e instanceof ErrorResponse response) {
            int status = response.getStatusCode().value();
            if (status < 500) return ResponseEntity.status(status).headers(response.getHeaders())
                    .cacheControl(CacheControl.noStore()).body(ApiError.of(code(status), List.of()));
        }
        return error(500, "INTERNAL_ERROR", List.of());
    }
    private static String code(int status) {
        return switch (status) {
            case 401 -> "INVALID_CREDENTIALS";
            case 403 -> "FORBIDDEN";
            case 404 -> "NOT_FOUND";
            case 405 -> "METHOD_NOT_ALLOWED";
            case 409 -> "CONFLICT";
            case 415 -> "UNSUPPORTED_MEDIA_TYPE";
            default -> "INVALID_REQUEST";
        };
    }
    private ResponseEntity<ApiError> error(int status, String code, List<ApiError.FieldError> fields) {
        return ResponseEntity.status(status).cacheControl(CacheControl.noStore()).body(ApiError.of(code, fields));
    }
}
