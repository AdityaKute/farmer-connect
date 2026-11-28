package com.farmerconnect.controller;

import com.farmerconnect.model.*;
import com.farmerconnect.repository.*;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api")
public class ApiController {
    private final UserRepository users;
    private final ReportRepository reports;
    private final NotificationRepository notifications;

    public ApiController(UserRepository users, ReportRepository reports, NotificationRepository notifications) {
        this.users = users; this.reports = reports; this.notifications = notifications;
    }

    private AppUser currentUser(Authentication authentication) {
        return users.findByPhone(authentication.getName())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authenticated user not found"));
    }

    @GetMapping("/farmer/dashboard")
    @PreAuthorize("hasRole('FARMER')")
    public Map<String, Object> farmerDashboard(Authentication authentication) {
        AppUser farmer = currentUser(authentication);
        return Map.of("farmer", farmer.getName(), "marketRates", List.of(),
                "notifications", notifications.findByRecipientOrderByIdDesc(farmer));
    }

    @GetMapping("/farmer/updates")
    @PreAuthorize("hasRole('FARMER')")
    public List<AgriculturalReport> farmerUpdates(Authentication authentication) {
        AppUser farmer = currentUser(authentication);
        return reports.findAll().stream()
                .filter(report -> report.getStatus() == ReportStatus.PUBLISHED || report.getStatus() == ReportStatus.APPROVED)
                .toList();
    }

    @GetMapping("/agent/tasks")
    @PreAuthorize("hasRole('SHETSAHAKARI')")
    public List<Map<String, Object>> agentTasks(Authentication authentication) {
        AppUser agent = currentUser(authentication);
        return List.of();
    }

    public record ReportRequest(String type, String title, String description, String location,
                                Double minimumPrice, Double maximumPrice, Double averagePrice) {}

    @PostMapping("/agent/reports")
    @PreAuthorize("hasRole('SHETSAHAKARI')")
    public AgriculturalReport submitReport(Authentication authentication, @RequestBody ReportRequest request) {
        AppUser agent = currentUser(authentication);
        if (agent.getStatus() != UserStatus.ACTIVE) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Agent account requires approval");
        }
        AgriculturalReport report = new AgriculturalReport(request.type(), request.title(),
                request.description(), request.location(), agent);
        report.setMinimumPrice(request.minimumPrice());
        report.setMaximumPrice(request.maximumPrice());
        report.setAveragePrice(request.averagePrice());
        if (request.averagePrice() != null &&
                (request.averagePrice() < 1500 || request.averagePrice() > 7000)) {
            report.setSuspicious(true);
        }
        report.setStatus(ReportStatus.SUBMITTED);
        return reports.save(report);
    }

    @GetMapping("/agent/reports")
    @PreAuthorize("hasRole('SHETSAHAKARI')")
    public List<AgriculturalReport> agentReports(Authentication authentication) {
        return reports.findBySubmittedBy(currentUser(authentication));
    }

    @GetMapping("/admin/dashboard")
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, Object> adminDashboard() {
        long farmers = users.findAll().stream().filter(u -> u.getRole() == Role.FARMER).count();
        long agents = users.findAll().stream().filter(u -> u.getRole() == Role.SHETSAHAKARI).count();
        long pending = reports.findAll().stream()
                .filter(r -> r.getStatus() == ReportStatus.SUBMITTED || r.getStatus() == ReportStatus.UNDER_REVIEW).count();
        return Map.of("farmers", farmers, "agents", agents, "pendingReports", pending, "reports", reports.findAll());
    }

    @GetMapping("/admin/reports")
    @PreAuthorize("hasRole('ADMIN')")
    public List<AgriculturalReport> adminReports() { return reports.findAll(); }

    @PostMapping("/admin/reports/{id}/approve")
    @PreAuthorize("hasRole('ADMIN')")
    public AgriculturalReport approveReport(@PathVariable UUID id) {
        AgriculturalReport report = reports.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Report not found"));
        report.setStatus(ReportStatus.APPROVED);
        return reports.save(report);
    }

    public record RejectRequest(String reason) {}

    @PostMapping("/admin/reports/{id}/reject")
    @PreAuthorize("hasRole('ADMIN')")
    public AgriculturalReport rejectReport(@PathVariable UUID id, @RequestBody RejectRequest request) {
        AgriculturalReport report = reports.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Report not found"));
        report.setStatus(ReportStatus.REJECTED);
        report.setRejectionReason(request.reason());
        return reports.save(report);
    }

    @PostMapping("/admin/agents/{id}/approve")
    @PreAuthorize("hasRole('ADMIN')")
    public AppUser approveAgent(@PathVariable UUID id) {
        AppUser agent = users.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Agent not found"));
        if (agent.getRole() != Role.SHETSAHAKARI) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "User is not an agent");
        agent.setStatus(UserStatus.ACTIVE);
        return users.save(agent);
    }

    @GetMapping("/notifications")
    public List<Notification> notifications(Authentication authentication) {
        return notifications.findByRecipientOrderByIdDesc(currentUser(authentication));
    }
}
