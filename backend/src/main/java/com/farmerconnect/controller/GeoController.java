package com.farmerconnect.controller;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/geo")
public class GeoController {
    private final JdbcTemplate jdbc;

    public GeoController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping("/states")
    public Object states() {
        return jdbc.query("SELECT id, code, name_mr, name_en FROM states WHERE deleted_at IS NULL",
                (rs, rowNum) -> Map.of("id", rs.getObject("id", UUID.class),
                        "code", rs.getString("code"),
                        "nameMr", rs.getString("name_mr"),
                        "nameEn", rs.getString("name_en")));
    }

    @GetMapping("/districts")
    public Object districts(@org.springframework.web.bind.annotation.RequestParam UUID stateId) {
        return jdbc.query("SELECT id, code, name_mr, name_en FROM districts WHERE state_id = ? AND deleted_at IS NULL",
                (rs, rowNum) -> Map.of("id", rs.getObject("id", UUID.class),
                        "code", rs.getString("code"),
                        "nameMr", rs.getString("name_mr"),
                        "nameEn", rs.getString("name_en")), stateId);
    }

    @GetMapping("/talukas")
    public Object talukas(@org.springframework.web.bind.annotation.RequestParam UUID districtId) {
        return jdbc.query("SELECT id, code, name_mr, name_en FROM talukas WHERE district_id = ? AND deleted_at IS NULL",
                (rs, rowNum) -> Map.of("id", rs.getObject("id", UUID.class),
                        "code", rs.getString("code"),
                        "nameMr", rs.getString("name_mr"),
                        "nameEn", rs.getString("name_en")), districtId);
    }

    @GetMapping("/villages")
    public Object villages(@org.springframework.web.bind.annotation.RequestParam UUID talukaId) {
        return jdbc.query("SELECT id, code, name_mr, name_en FROM villages WHERE taluka_id = ? AND deleted_at IS NULL",
                (rs, rowNum) -> Map.of("id", rs.getObject("id", UUID.class),
                        "code", rs.getString("code"),
                        "nameMr", rs.getString("name_mr"),
                        "nameEn", rs.getString("name_en")), talukaId);
    }
}
