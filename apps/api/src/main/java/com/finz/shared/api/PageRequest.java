package com.finz.shared.api;

/** Zero-based pages. Endpoints choose an explicit, stable database sort. */
public record PageRequest(int page, int size) {
    public PageRequest {
        if (page < 0 || size < 1 || size > 100) throw new ApiFailure(400,"INVALID_REQUEST");
    }
    public long offset() { return (long) page * size; }
}
