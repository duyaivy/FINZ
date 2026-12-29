package com.finz.identity.internal;

public final class AuthFailure extends RuntimeException {
    private final int status;
    private final String code;
    public AuthFailure(int status, String code) { super(code); this.status=status; this.code=code; }
    public int status() { return status; }
    public String code() { return code; }
    static AuthFailure unauthorized() { return new AuthFailure(401, "INVALID_CREDENTIALS"); }
}
