package com.farmerconnect.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;

@Configuration
public class StartupGuard {
    private final Environment environment;
    private final String jwtSecret;

    public StartupGuard(Environment environment, @Value("${app.jwt-secret:}") String jwtSecret) {
        this.environment = environment;
        this.jwtSecret = jwtSecret;
    }

    @jakarta.annotation.PostConstruct
    void validate() {
        String[] profiles = environment.getActiveProfiles();
        boolean prod = java.util.Arrays.asList(profiles).contains("prod");
        boolean unsafe = java.util.Arrays.asList(profiles).contains("dev")
                || java.util.Arrays.asList(profiles).contains("demo");
        if (prod && unsafe) {
            throw new IllegalStateException("prod profile cannot run with dev or demo");
        }
        if (prod && (jwtSecret == null || jwtSecret.trim().length() < 32)) {
            throw new IllegalStateException("JWT_SECRET must be at least 32 characters in prod");
        }
    }
}
