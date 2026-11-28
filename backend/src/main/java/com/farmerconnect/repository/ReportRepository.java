package com.farmerconnect.repository;

import com.farmerconnect.model.AgriculturalReport;
import com.farmerconnect.model.AppUser;
import com.farmerconnect.model.ReportStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.UUID;

public interface ReportRepository extends JpaRepository<AgriculturalReport, UUID> {
    List<AgriculturalReport> findBySubmittedBy(AppUser submittedBy);
    List<AgriculturalReport> findByStatus(ReportStatus status);
}
