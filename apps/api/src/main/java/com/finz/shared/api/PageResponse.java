package com.finz.shared.api;

import java.util.List;

public record PageResponse<T>(List<T> items, int page, int size, long totalElements) {
    public PageResponse {
        new PageRequest(page,size);
        if (totalElements < 0 || items.size() > size) throw new IllegalArgumentException("Invalid page result");
        items = List.copyOf(items);
    }
    @com.fasterxml.jackson.annotation.JsonProperty
    public long totalPages() { return totalElements / size + (totalElements % size == 0 ? 0 : 1); }
}
