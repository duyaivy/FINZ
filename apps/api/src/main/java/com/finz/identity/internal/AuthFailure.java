package com.finz.identity.internal;

import com.finz.shared.api.ApiFailure;

public final class AuthFailure extends ApiFailure {
    public AuthFailure(int status, String code) { super(status, code); }
    static AuthFailure unauthorized() { return new AuthFailure(401, "INVALID_CREDENTIALS"); }
}
