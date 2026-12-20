package com.urbexarchive.controller;

import com.urbexarchive.dto.PlaceDtos;
import com.urbexarchive.dto.ReportDtos;
import com.urbexarchive.service.ReportService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class ReportAdminController {

    private final ReportService reportService;

    public ReportAdminController(ReportService reportService) {
        this.reportService = reportService;
    }

    @GetMapping("/reports/summary")
    public ResponseEntity<ReportDtos.SummaryReportResponse> summaryReport() {
        return ResponseEntity.ok(reportService.getSummaryReport());
    }

    @GetMapping("/admin/query-logs")
    @PreAuthorize("hasRole('ADMINISTRATOR')")
    public ResponseEntity<PlaceDtos.PagedResponse<ReportDtos.QueryLogEntry>> queryLogs(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size
    ) {
        return ResponseEntity.ok(reportService.getQueryLogs(page, size));
    }
}
