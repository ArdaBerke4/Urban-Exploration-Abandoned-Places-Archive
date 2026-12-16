package com.urbexarchive.service;

import com.urbexarchive.dto.PlaceDtos;
import com.urbexarchive.dto.ReportDtos;
import com.urbexarchive.repository.ReportQueryLogRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ReportService {

    private final ReportQueryLogRepository repository;

    public ReportService(ReportQueryLogRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public ReportDtos.SummaryReportResponse getSummaryReport() {
        return new ReportDtos.SummaryReportResponse(
                repository.countActivePlaces(),
                repository.countExplorations(),
                repository.countMedia(),
                repository.countOpenHazards(),
                repository.countActiveProjects(),
                repository.findMostExploredPlaces(10),
                repository.findPlacesWithOpenHazards(20),
                repository.findPlacesWithActiveRestorations(20),
                repository.findPlacesPerCity()
        );
    }

    @Transactional(readOnly = true)
    public PlaceDtos.PagedResponse<ReportDtos.QueryLogEntry> getQueryLogs(int page, int size) {
        int safePage = Math.max(0, page);
        int safeSize = Math.min(Math.max(1, size), 200);
        List<ReportDtos.QueryLogEntry> items = repository.findQueryLogs(safeSize, safePage * safeSize);
        long total = repository.countQueryLogs();
        int totalPages = (int) Math.ceil((double) total / safeSize);
        return new PlaceDtos.PagedResponse<>(items, safePage, safeSize, total, totalPages);
    }
}
