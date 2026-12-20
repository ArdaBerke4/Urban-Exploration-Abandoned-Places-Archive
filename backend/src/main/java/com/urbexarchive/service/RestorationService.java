package com.urbexarchive.service;

import com.urbexarchive.dto.RestorationDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.repository.RestorationRepository;
import com.urbexarchive.repository.UserRepository;
import com.urbexarchive.security.UserPrincipal;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
public class RestorationService {

    private final RestorationRepository repository;
    private final PlaceRepository placeRepository;
    private final UserRepository userRepository;

    public RestorationService(
            RestorationRepository repository,
            PlaceRepository placeRepository,
            UserRepository userRepository
    ) {
        this.repository = repository;
        this.placeRepository = placeRepository;
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public List<RestorationDtos.OrganizationResponse> listOrganizations() {
        return repository.findAllOrganizations();
    }

    @Transactional
    public RestorationDtos.OrganizationResponse registerOrganization(
            RestorationDtos.OrganizationRequest request,
            UserPrincipal actor
    ) {
        Integer orgId = repository.insertOrganization(
                request.organizationName(), request.organizationType(), request.contactEmail());
        // If an unaffiliated Organization Representative registers their org, link their account
        if (actor.hasRole("Organization Representative") && actor.getOrganizationId() == null) {
            userRepository.updateOrganizationAffiliation(actor.getUserId(), orgId);
        }
        return repository.findOrganizationById(orgId).orElseThrow();
    }

    @Transactional
    public RestorationDtos.OrganizationResponse updateOrganization(
            Integer orgId,
            RestorationDtos.OrganizationRequest request,
            UserPrincipal actor
    ) {
        enforceOrgOwnership(orgId, actor);
        int updated = repository.updateOrganization(
                orgId, request.organizationName(), request.organizationType(), request.contactEmail());
        if (updated == 0) {
            throw ApiException.notFound("Organization not found: " + orgId);
        }
        return repository.findOrganizationById(orgId).orElseThrow();
    }

    @Transactional(readOnly = true)
    public List<RestorationDtos.RestorationProjectResponse> listProjectsByPlace(Integer placeId) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        return repository.findProjectsByPlaceId(placeId);
    }

    @Transactional(readOnly = true)
    public RestorationDtos.RestorationProjectResponse getProject(Integer projectId) {
        return repository.findProjectById(projectId)
                .orElseThrow(() -> ApiException.notFound("Restoration project not found: " + projectId));
    }

    /**
     * Transaction T8: Find or insert ORGANIZATION (respecting C-17), insert RESTORATION_PROJECT,
     * and optionally insert the first RESTORATION_ACTIVITY atomically.
     */
    @Transactional
    public RestorationDtos.RestorationProjectResponse createProject(
            Integer placeId,
            RestorationDtos.CreateRestorationProjectRequest request,
            UserPrincipal actor
    ) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }

        String status = request.projectStatus() != null ? request.projectStatus() : "planned";
        validateProjectDatesAndStatus(request.startDate(), request.endDate(), status);

        Integer organizationId = resolveAndAuthorizeOrganizationForProject(request, actor);

        Integer projectId = repository.insertProject(
                placeId,
                organizationId,
                request.projectName(),
                request.startDate(),
                request.endDate(),
                status
        );

        if (request.initialActivity() != null) {
            repository.insertActivity(
                    projectId,
                    request.initialActivity().activityDate(),
                    request.initialActivity().activityType(),
                    request.initialActivity().description()
            );
        }

        return getProject(projectId);
    }

    @Transactional
    public RestorationDtos.RestorationProjectResponse updateProject(
            Integer projectId,
            RestorationDtos.UpdateRestorationProjectRequest request,
            UserPrincipal actor
    ) {
        RestorationDtos.RestorationProjectResponse existing = getProject(projectId);
        enforceOrgOwnership(existing.organizationId(), actor);

        String name = request.projectName() != null && !request.projectName().isBlank()
                ? request.projectName() : existing.projectName();
        LocalDate start = request.startDate() != null ? request.startDate() : existing.startDate();
        LocalDate end = request.endDate() != null ? request.endDate() : existing.endDate();
        String status = request.projectStatus() != null ? request.projectStatus() : existing.projectStatus();

        validateProjectDatesAndStatus(start, end, status);
        repository.updateProject(projectId, name, start, end, status);
        return getProject(projectId);
    }

    @Transactional(readOnly = true)
    public List<RestorationDtos.ActivityResponse> listActivities(Integer projectId) {
        getProject(projectId);
        return repository.findActivitiesByProjectId(projectId);
    }

    @Transactional
    public RestorationDtos.ActivityResponse addActivity(
            Integer projectId,
            RestorationDtos.CreateActivityRequest request,
            UserPrincipal actor
    ) {
        RestorationDtos.RestorationProjectResponse project = getProject(projectId);
        enforceOrgOwnership(project.organizationId(), actor);

        Integer activityId = repository.insertActivity(
                projectId,
                request.activityDate(),
                request.activityType(),
                request.description()
        );
        return repository.findActivityById(activityId).orElseThrow();
    }

    private Integer resolveAndAuthorizeOrganizationForProject(
            RestorationDtos.CreateRestorationProjectRequest request,
            UserPrincipal actor
    ) {
        if (request.organizationId() != null) {
            repository.findOrganizationById(request.organizationId())
                    .orElseThrow(() -> ApiException.notFound("Organization not found: " + request.organizationId()));
            enforceOrgOwnership(request.organizationId(), actor);
            return request.organizationId();
        }
        if (request.organization() != null) {
            if (!actor.hasRole("Administrator") && actor.getOrganizationId() != null) {
                throw ApiException.forbidden("Organization Representatives may only manage their affiliated organization (C-17)");
            }
            Integer newOrgId = repository.insertOrganization(
                    request.organization().organizationName(),
                    request.organization().organizationType(),
                    request.organization().contactEmail()
            );
            if (!actor.hasRole("Administrator") && actor.getOrganizationId() == null) {
                userRepository.updateOrganizationAffiliation(actor.getUserId(), newOrgId);
            }
            return newOrgId;
        }
        if (actor.getOrganizationId() != null) {
            return actor.getOrganizationId();
        }
        throw ApiException.badRequest("organizationId or organization details must be provided");
    }

    private void enforceOrgOwnership(Integer targetOrgId, UserPrincipal actor) {
        if (actor.hasRole("Administrator")) {
            return;
        }
        if (actor.getOrganizationId() == null || !actor.getOrganizationId().equals(targetOrgId)) {
            throw ApiException.forbidden("Organization Representatives may only manage restoration projects for their own organization (C-17)");
        }
    }

    private void validateProjectDatesAndStatus(LocalDate startDate, LocalDate endDate, String status) {
        if (endDate != null && endDate.isBefore(startDate)) {
            throw ApiException.badRequest("endDate cannot be earlier than startDate (C-12)");
        }
        if ("completed".equals(status) && endDate == null) {
            throw ApiException.badRequest("A completed restoration project must have an endDate (C-12)");
        }
    }
}
