package com.finz.shared.api;

/** A public, stable failure code; never put submitted values or internal messages in it. */
public class ApiFailure extends RuntimeException {
    private final int status;
    private final String code;
    public ApiFailure(int status, String code) {
        super(code);
        if (status < 400 || status > 599 || code == null || !code.matches("[A-Z][A-Z0-9_]{0,63}"))
            throw new IllegalArgumentException("Invalid API failure definition");
        this.status = status;
        this.code = code;
    }
    public int status() { return status; }
    public String code() { return code; }
}
