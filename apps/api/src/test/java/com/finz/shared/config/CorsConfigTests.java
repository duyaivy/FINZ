package com.finz.shared.config;

import static org.assertj.core.api.Assertions.*;
import org.junit.jupiter.api.Test;

class CorsConfigTests {
    @Test void rejectsWildcardAndOriginsWithCredentialsPathsQueriesOrFragments() {
        for (String value : new String[]{"*","https://*.example.com","https://trusted.example/path","https://user:pass@trusted.example","https://trusted.example?query","https://trusted.example#fragment","file:///tmp/test","https://trusted.example/"})
            assertThatThrownBy(() -> new CorsConfig().corsConfigurer(value)).isInstanceOf(IllegalArgumentException.class);
    }
    @Test void acceptsExactOriginsAndEmptyListForSameOriginDeployment() {
        assertThatCode(() -> new CorsConfig().corsConfigurer(" http://localhost:5173 , https://admin.example.com ,http://localhost:5173 ")).doesNotThrowAnyException();
        assertThatCode(() -> new CorsConfig().corsConfigurer("")).doesNotThrowAnyException();
    }
}
