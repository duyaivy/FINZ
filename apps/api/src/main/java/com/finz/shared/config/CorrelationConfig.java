package com.finz.shared.config;

import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.Ordered;

@Configuration
class CorrelationConfig {
    @Bean FilterRegistrationBean<CorrelationFilter> correlationRegistration() {
        // Register the filter itself outside Modulith AOP: servlet init() is final.
        var registration = new FilterRegistrationBean<>(new CorrelationFilter());
        registration.setOrder(Ordered.HIGHEST_PRECEDENCE);
        return registration;
    }
}
