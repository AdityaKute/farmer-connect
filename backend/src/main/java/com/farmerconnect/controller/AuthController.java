package com.farmerconnect.controller;

import com.farmerconnect.model.AppUser;
import com.farmerconnect.repository.UserRepository;
import com.farmerconnect.security.JwtService;
import jakarta.validation.constraints.NotBlank;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final UserRepository users;
    private final JwtService jwtService;
    private final Map<String, String> otpRequests = new ConcurrentHashMap<>();

    public AuthController(UserRepository users, JwtService jwtService) {
        this.users = users; this.jwtService = jwtService;
    }

    public record OtpRequest(@NotBlank String mobile) {}
    public record OtpVerify(@NotBlank String mobile, @NotBlank String otp) {}

    @PostMapping("/otp/request")
    public ResponseEntity<?> requestOtp(@RequestBody OtpRequest request) {
        if (users.findByPhone(request.mobile()).isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Mobile number is not registered");
        }
        return ResponseEntity.ok(Map.of("message", "If the number is registered, an OTP will be sent"));
    }

    @PostMapping("/otp/verify")
    public ResponseEntity<?> verifyOtp(@RequestBody OtpVerify request) {
        String expected = otpRequests.get(request.mobile());
        if (expected == null || !expected.equals(request.otp())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid OTP");
        }
        AppUser user = users.findByPhone(request.mobile())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "User not found"));
        if (user.getStatus().name().equals("SUSPENDED")) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Account is suspended");
        }
        otpRequests.remove(request.mobile());
        String token = jwtService.generateToken(user.getMobile(), user.getRole().name());
        return ResponseEntity.ok(Map.of("token", token, "role", user.getRole().name(),
                "name", user.getName(), "mobile", user.getMobile()));
    }

    @GetMapping("/me")
    public ResponseEntity<?> me(Authentication authentication) {
        if (authentication == null) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authentication required");
        }
        AppUser user = users.findByPhone(authentication.getName())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "User not found"));
        return ResponseEntity.ok(Map.of(
                "name", user.getName(),
                "mobile", user.getMobile(),
                "role", user.getRole().name()));
    }

    @PostMapping("/logout")
    public ResponseEntity<?> logout(Authentication authentication) {
        if (authentication != null) {
            SecurityContextHolder.clearContext();
        }
        return ResponseEntity.noContent().build();
    }

    public record ProfileUpdate(String name, String locale, String village, String taluka, String district) {}

    @PatchMapping("/me")
    public ResponseEntity<?> updateMe(Authentication authentication, @RequestBody ProfileUpdate update) {
        if (authentication == null) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authentication required");
        }
        AppUser user = users.findByPhone(authentication.getName())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "User not found"));
        if (update.name() != null && !update.name().isBlank()) user.setName(update.name().trim());
        if (update.locale() != null && (update.locale().equals("mr") || update.locale().equals("en"))) {
            user.setPreferredLanguage(update.locale());
        }
        AppUser saved = users.save(user);
        return ResponseEntity.ok(Map.of(
                "name", saved.getName(),
                "mobile", saved.getMobile(),
                "role", saved.getRole().name(),
                "locale", saved.getPreferredLanguage()));
    }
}
