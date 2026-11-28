package com.farmerconnect.model;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "app_users")
public class AppUser {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    @Column(nullable = false, unique = true) private String phone;
    @Column(name = "name_mr", nullable = false) private String nameMr;
    @Column(name = "name_en") private String nameEn;
    @Enumerated(EnumType.STRING) @Column(nullable = false) private Role role;
    @Enumerated(EnumType.STRING) @Column(nullable = false) private UserStatus status = UserStatus.PENDING;
    @Column(nullable = false) private String locale = "mr";
    @Column(nullable = false, updatable = false) private Instant createdAt = Instant.now();
    @Column(nullable = false) private Instant updatedAt = Instant.now();
    private UUID createdBy;
    private UUID updatedBy;

    public AppUser() {}
    public AppUser(String nameMr, String phone, Role role) { this.nameMr = nameMr; this.phone = phone; this.role = role; }
    public UUID getId() { return id; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getNameMr() { return nameMr; }
    public void setNameMr(String nameMr) { this.nameMr = nameMr; }
    public String getNameEn() { return nameEn; }
    public void setNameEn(String nameEn) { this.nameEn = nameEn; }
    public String getName() { return nameMr; }
    public void setName(String name) { this.nameMr = name; }
    public String getMobile() { return phone; }
    public Role getRole() { return role; }
    public UserStatus getStatus() { return status; }
    public void setStatus(UserStatus status) { this.status = status; }
    public String getLocale() { return locale; }
    public void setLocale(String locale) { this.locale = locale; }
    public String getPreferredLanguage() { return locale; }
    public void setPreferredLanguage(String locale) { this.locale = locale; }
}
