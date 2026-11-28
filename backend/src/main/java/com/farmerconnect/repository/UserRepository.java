package com.farmerconnect.repository;

import com.farmerconnect.model.AppUser;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<AppUser, UUID> {
    Optional<AppUser> findByPhone(String phone);
    Optional<AppUser> findByMobile(String mobile);
}
