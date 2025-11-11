package com.phishguard.model;

import javax.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "domain_blacklist")
public class DomainBlacklist {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "domain", nullable = false, unique = true)
    private String domain;

    @Column(name = "reason", length = 500)
    private String reason;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "added_by")
    private User addedBy;

    @Column(name = "added_at", updatable = false)
    private LocalDateTime addedAt;

    @Column(name = "is_active")
    private Boolean isActive = true;

    // Constructors
    public DomainBlacklist() {
    }

    public DomainBlacklist(String domain, String reason, User addedBy) {
        this.domain = domain;
        this.reason = reason;
        this.addedBy = addedBy;
    }

    // Lifecycle callbacks
    @PrePersist
    protected void onCreate() {
        addedAt = LocalDateTime.now();
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getDomain() {
        return domain;
    }

    public void setDomain(String domain) {
        this.domain = domain;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public User getAddedBy() {
        return addedBy;
    }

    public void setAddedBy(User addedBy) {
        this.addedBy = addedBy;
    }

    public LocalDateTime getAddedAt() {
        return addedAt;
    }

    public void setAddedAt(LocalDateTime addedAt) {
        this.addedAt = addedAt;
    }

    public Boolean getIsActive() {
        return isActive;
    }

    public void setIsActive(Boolean isActive) {
        this.isActive = isActive;
    }

    @Override
    public String toString() {
        return "DomainBlacklist{" +
                "id=" + id +
                ", domain='" + domain + '\'' +
                ", reason='" + reason + '\'' +
                ", isActive=" + isActive +
                ", addedAt=" + addedAt +
                '}';
    }
}

