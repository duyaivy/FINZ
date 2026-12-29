package com.finz.identity.api;

import com.finz.identity.internal.AuthFailure;
import java.util.Map;
import org.springframework.http.*;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.mail.MailException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.resource.NoResourceFoundException;

@RestControllerAdvice
class AuthErrors {
    @ExceptionHandler(org.springframework.security.access.AccessDeniedException.class)
    ResponseEntity<?> forbidden(Exception e) { return error(403,"FORBIDDEN"); }
    @ExceptionHandler(org.springframework.security.core.AuthenticationException.class)
    ResponseEntity<?> unauthorized(Exception e) { return error(401,"INVALID_CREDENTIALS"); }
    @ExceptionHandler(AuthFailure.class) ResponseEntity<?> auth(AuthFailure e) { return error(e.status(),e.code()); }
    @ExceptionHandler({MethodArgumentNotValidException.class,HttpMessageNotReadableException.class})
    ResponseEntity<?> invalid(Exception e) { return error(400,"INVALID_REQUEST"); }
    @ExceptionHandler(MailException.class) ResponseEntity<?> mail(MailException e) { return error(503,"SERVICE_UNAVAILABLE"); }
    @ExceptionHandler(NoResourceFoundException.class) ResponseEntity<?> missing(Exception e) { return error(404,"NOT_FOUND"); }
    @ExceptionHandler(Exception.class) ResponseEntity<?> server(Exception e) { return error(500,"INTERNAL_ERROR"); }
    private ResponseEntity<?> error(int status,String code) {
        return ResponseEntity.status(status).cacheControl(CacheControl.noStore()).body(Map.of("code",code,"message","Request could not be completed"));
    }
}
