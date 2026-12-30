package com.finz.shared.api;

import static org.assertj.core.api.Assertions.*;
import java.util.*;
import org.junit.jupiter.api.Test;

class PageContractTests {
    @Test void rejectsOutOfRangePaginationBeforeDatabaseAccess() {
        for (int[] input : List.of(new int[]{-1,20}, new int[]{0,0}, new int[]{0,101}))
            assertThatThrownBy(() -> new PageRequest(input[0],input[1])).isInstanceOf(ApiFailure.class);
        assertThat(new PageRequest(Integer.MAX_VALUE,100).offset()).isEqualTo(214748364700L);
    }
    @Test void computesPagesWithoutOverflowAndSnapshotsItems() {
        var items = new ArrayList<>(List.of("lesson"));
        var response = new PageResponse<>(items,0,20,41);
        items.clear();
        assertThat(response.items()).containsExactly("lesson");
        assertThat(response.totalPages()).isEqualTo(3);
        assertThat(new PageResponse<>(List.of(),0,20,0).totalPages()).isZero();
        assertThat(new PageResponse<>(List.of(),0,100,Long.MAX_VALUE).totalPages()).isEqualTo(92233720368547759L);
        assertThatThrownBy(() -> new PageResponse<>(List.of(),0,20,-1)).isInstanceOf(IllegalArgumentException.class);
    }
}
