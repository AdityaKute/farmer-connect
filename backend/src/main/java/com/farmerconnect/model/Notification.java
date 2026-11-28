package com.farmerconnect.model;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "notifications")
public class Notification {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    @Column(nullable = false) private String title;
    @Column(nullable = false, length = 2000) private String message;
    @ManyToOne(optional = false) private AppUser recipient;
    private boolean read;
    @Column(nullable = false, updatable = false) private Instant createdAt = Instant.now();

    public Notification() {}
    public Notification(String title, String message, AppUser recipient) { this.title = title; this.message = message; this.recipient = recipient; }
    public UUID getId() { return id; }
    public String getTitle() { return title; }
    public String getMessage() { return message; }
    public boolean isRead() { return read; }
    public void setRead(boolean read) { this.read = read; }
}
