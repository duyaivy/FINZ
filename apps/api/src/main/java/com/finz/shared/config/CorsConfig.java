package com.finz.shared.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class CorsConfig {

	@Bean
	WebMvcConfigurer corsConfigurer(
			@Value("${finz.cors.allowed-origins:http://localhost:5173}") String allowedOrigins
	) {
		String[] origins = java.util.Arrays.stream(allowedOrigins.split(","))
                .map(String::strip).filter(value -> !value.isEmpty()).distinct().toArray(String[]::new);
        for (String origin : origins) {
            java.net.URI uri;
            try { uri = java.net.URI.create(origin); }
            catch (IllegalArgumentException e) { throw new IllegalArgumentException("CORS requires exact HTTP origins"); }
            if (!("http".equals(uri.getScheme()) || "https".equals(uri.getScheme()))
                    || uri.getHost() == null || origin.contains("*") || uri.getUserInfo() != null
                    || (uri.getRawPath() != null && !uri.getRawPath().isEmpty())
                    || uri.getRawQuery() != null || uri.getRawFragment() != null
                    || uri.getPort() > 65535 || uri.getPort() == 0)
                throw new IllegalArgumentException("CORS requires exact HTTP origins");
        }
		return new WebMvcConfigurer() {
			@Override
			public void addCorsMappings(CorsRegistry registry) {
				registry.addMapping("/api/**")
						.allowedOrigins(origins)
						.allowedMethods("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS")
						.allowedHeaders("*")
						.exposedHeaders("X-Correlation-ID");
			}
		};
	}
}
