package com.ledgerpay.config;

import org.junit.jupiter.api.Test;
import org.springframework.core.io.ClassPathResource;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static org.junit.jupiter.api.Assertions.assertTrue;

class DemoSeedPasswordTest {

    @Test
    void postgresDemoSeedHashMatchesDocumentedPassword() throws IOException {
        String migration;
        try (var input = new ClassPathResource("db/migration/V4__seed_demo_data.sql").getInputStream()) {
            migration = new String(input.readAllBytes(), StandardCharsets.UTF_8);
        }
        Matcher matcher = Pattern.compile(
                "\\(1,\\s*'Aarav Sharma',\\s*'aarav@ledgerpay\\.in',\\s*'([^']+)'"
        ).matcher(migration);
        assertTrue(matcher.find(), "Could not locate the seeded Aarav password hash.");

        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String seedHash = matcher.group(1);
        String correctionMigration;
        try (var input = new ClassPathResource("db/migration/V6__fix_demo_password_hashes.sql")
                .getInputStream()) {
            correctionMigration = new String(input.readAllBytes(), StandardCharsets.UTF_8);
        }
        assertTrue(correctionMigration.contains(seedHash),
                "V6 must repair existing installs with the same verified password hash as V4.");
        assertTrue(encoder.matches("demo1234", seedHash),
                () -> "V4 seed hash does not match demo1234; generated replacement: "
                        + encoder.encode("demo1234"));
    }
}
