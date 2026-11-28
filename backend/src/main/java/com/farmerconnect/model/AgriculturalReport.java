package com.farmerconnect.model;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "agricultural_reports")
public class AgriculturalReport {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    @Column(name = "report_type", nullable = false) private String type;
    @Column(nullable = false) private String title;
    @Column(length = 4000) private String description;
    @Column(name = "location_text", nullable = false) private String location;
    private Double minimumPrice;
    private Double maximumPrice;
    private Double averagePrice;
    private boolean suspicious;
    @Enumerated(EnumType.STRING) @Column(nullable = false) private ReportStatus status = ReportStatus.SUBMITTED;
    private String rejectionReason;
    @ManyToOne(optional = false) @JoinColumn(name = "submitted_by") private AppUser submittedBy;
    @Column(nullable = false, updatable = false) private Instant submittedAt = Instant.now();

    public AgriculturalReport() {}
    public AgriculturalReport(String type, String title, String description, String location, AppUser submittedBy) {
        this.type = type; this.title = title; this.description = description; this.location = location; this.submittedBy = submittedBy;
    }
    public UUID getId() { return id; }
    public String getType() { return type; }
    public String getTitle() { return title; }
    public String getDescription() { return description; }
    public String getLocation() { return location; }
    public Double getMinimumPrice() { return minimumPrice; }
    public void setMinimumPrice(Double minimumPrice) { this.minimumPrice = minimumPrice; }
    public Double getMaximumPrice() { return maximumPrice; }
    public void setMaximumPrice(Double maximumPrice) { this.maximumPrice = maximumPrice; }
    public Double getAveragePrice() { return averagePrice; }
    public void setAveragePrice(Double averagePrice) { this.averagePrice = averagePrice; }
    public boolean isSuspicious() { return suspicious; }
    public void setSuspicious(boolean suspicious) { this.suspicious = suspicious; }
    public ReportStatus getStatus() { return status; }
    public void setStatus(ReportStatus status) { this.status = status; }
    public String getRejectionReason() { return rejectionReason; }
    public void setRejectionReason(String rejectionReason) { this.rejectionReason = rejectionReason; }
    public AppUser getSubmittedBy() { return submittedBy; }
    public Instant getSubmittedAt() { return submittedAt; }
}
