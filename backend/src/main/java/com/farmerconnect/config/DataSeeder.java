package com.farmerconnect.config;

import com.farmerconnect.model.*;
import com.farmerconnect.repository.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

@Configuration
@Profile("demo")
public class DataSeeder {
    @Bean
    CommandLineRunner seed(UserRepository users, ReportRepository reports) {
        return args -> {
            if (users.count() == 0) {
                AppUser farmer = new AppUser("राजेश पाटील", "9876543210", Role.FARMER);
                AppUser agent = new AppUser("सुनील खरात", "9876543211", Role.SHETSAHAKARI);
                AppUser admin = new AppUser("Admin User", "9876543212", Role.ADMIN);
                users.save(farmer); users.save(agent); users.save(admin);

                AgriculturalReport report = new AgriculturalReport("MARKET_RATE", "Soybean market rate", "Soybean arrivals and average rates.", "Rahuri APMC", agent);
                report.setMinimumPrice(4620.0); report.setMaximumPrice(5080.0); report.setAveragePrice(4860.0);
                report.setStatus(ReportStatus.SUBMITTED);
                reports.save(report);
            }
        };
    }
}
