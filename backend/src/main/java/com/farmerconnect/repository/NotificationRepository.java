package com.farmerconnect.repository;

import com.farmerconnect.model.Notification;
import com.farmerconnect.model.AppUser;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.UUID;

public interface NotificationRepository extends JpaRepository<Notification, UUID> {
    List<Notification> findByRecipientOrderByIdDesc(AppUser recipient);
}
