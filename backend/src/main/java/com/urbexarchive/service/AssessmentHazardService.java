package com.urbexarchive.service;

import com.urbexarchive.dto.AssessmentHazardDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.AssessmentHazardRepository;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.security.UserPrincipal;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class AssessmentHazardService {

    private final AssessmentHazardRepository repository;
    private final PlaceRepository placeRepository;

    public AssessmentHazardService(AssessmentHazardRepository repository, PlaceRepository placeRepository) {
        this.repository = repository;
        this.placeRepository = placeRepository;
    }

    @Transactional(readOnly = true)
    public List<AssessmentHazardDtos.AssessmentResponse> listAssessments(Integer placeId) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        return repository.findAssessmentsByPlaceId(placeId);
    }

    @Transactional
    public AssessmentHazardDtos.AssessmentResponse createAssessment(
            Integer placeId,
            AssessmentHazardDtos.CreateAssessmentRequest request,
            UserPrincipal author
    ) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        Integer id = repository.insertAssessment(
                placeId,
                author.getUserId(),
                request.assessmentDate(),
                request.structuralCondition(),
                request.damageLevel(),
                request.notes()
        );
        return repository.findAssessmentById(id).orElseThrow();
    }

    @Transactional(readOnly = true)
    public List<AssessmentHazardDtos.HazardReportResponse> listHazardsByPlace(Integer placeId) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        return repository.findHazardsByPlaceId(placeId);
    }

    @Transactional(readOnly = true)
    public List<AssessmentHazardDtos.HazardReportResponse> listModerationQueue(String status) {
        return repository.findHazardsByStatus(status);
    }

    /**
     * Transaction T6: Insert HAZARD_REPORT initialized with status 'open'.
     */
    @Transactional
    public AssessmentHazardDtos.HazardReportResponse submitHazardReport(
            Integer placeId,
            AssessmentHazardDtos.CreateHazardReportRequest request,
            UserPrincipal reporter
    ) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        Integer id = repository.insertHazardReport(
                placeId,
                reporter.getUserId(),
                request.reportDate(),
                request.hazardType(),
                request.severity(),
                request.description()
        );
        return repository.findHazardById(id).orElseThrow();
    }

    /**
     * Transaction T7: Moderator/Admin updates report_status, recording reviewed_by and reviewed_at (C-10).
     */
    @Transactional
    public AssessmentHazardDtos.HazardReportResponse reviewHazardReport(
            Integer hazardId,
            AssessmentHazardDtos.ReviewHazardReportRequest request,
            UserPrincipal moderator
    ) {
        int updated = repository.reviewHazardReport(hazardId, moderator.getUserId(), request.reportStatus());
        if (updated == 0) {
            throw ApiException.notFound("Hazard report not found: " + hazardId);
        }
        return repository.findHazardById(hazardId).orElseThrow();
    }
}
