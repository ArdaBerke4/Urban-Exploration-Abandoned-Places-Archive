package com.urbexarchive.service;

import com.urbexarchive.dto.ExplorationDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.ExplorationRepository;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.repository.UserRepository;
import com.urbexarchive.security.UserPrincipal;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ExplorationService {

    private final ExplorationRepository explorationRepository;
    private final PlaceRepository placeRepository;
    private final UserRepository userRepository;

    public ExplorationService(
            ExplorationRepository explorationRepository,
            PlaceRepository placeRepository,
            UserRepository userRepository
    ) {
        this.explorationRepository = explorationRepository;
        this.placeRepository = placeRepository;
        this.userRepository = userRepository;
    }

    /**
     * Transaction T3: Insert EXPLORATION (leader = authenticated user) and insert
     * EXPLORATION_PARTICIPANT rows. DB trigger trg_exploration_leader_participant
     * guarantees the leader is always included as a participant (C-7).
     */
    @Transactional
    public ExplorationDtos.ExplorationResponse createExploration(
            Integer placeId,
            ExplorationDtos.CreateExplorationRequest request,
            UserPrincipal leader
    ) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }

        Integer explorationId = explorationRepository.insertExploration(
                placeId,
                leader.getUserId(),
                request.explorationDate(),
                request.purpose(),
                request.notes()
        );

        // Leader is auto-inserted by DB trigger; add any additional participants
        if (request.participantUserIds() != null) {
            for (Integer participantId : request.participantUserIds()) {
                if (participantId == null || participantId.equals(leader.getUserId())) {
                    continue;
                }
                if (!userRepository.existsById(participantId)) {
                    throw ApiException.notFound("Participant user not found: " + participantId);
                }
                explorationRepository.addParticipant(explorationId, participantId);
            }
        }

        return explorationRepository.findById(explorationId).orElseThrow();
    }

    @Transactional(readOnly = true)
    public List<ExplorationDtos.ExplorationResponse> listByPlace(Integer placeId) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        return explorationRepository.findByPlaceId(placeId);
    }

    @Transactional(readOnly = true)
    public List<ExplorationDtos.ExplorationResponse> listMyExplorations(Integer userId) {
        return explorationRepository.findByUserId(userId);
    }

    @Transactional(readOnly = true)
    public ExplorationDtos.ExplorationResponse getById(Integer explorationId) {
        return explorationRepository.findById(explorationId)
                .orElseThrow(() -> ApiException.notFound("Exploration not found: " + explorationId));
    }

    @Transactional
    public ExplorationDtos.ExplorationResponse addParticipant(
            Integer explorationId,
            Integer userId,
            UserPrincipal actor
    ) {
        ExplorationDtos.ExplorationResponse exploration = getById(explorationId);
        ensureLeaderOrAdmin(exploration, actor);
        if (!userRepository.existsById(userId)) {
            throw ApiException.notFound("User not found: " + userId);
        }
        explorationRepository.addParticipant(explorationId, userId);
        return getById(explorationId);
    }

    @Transactional
    public void removeParticipant(Integer explorationId, Integer userId, UserPrincipal actor) {
        ExplorationDtos.ExplorationResponse exploration = getById(explorationId);
        ensureLeaderOrAdmin(exploration, actor);
        if (exploration.leaderId().equals(userId)) {
            throw ApiException.badRequest("The exploration leader cannot be removed from participants (C-7)");
        }
        int removed = explorationRepository.removeParticipant(explorationId, userId);
        if (removed == 0) {
            throw ApiException.notFound("User is not a participant of this exploration");
        }
    }

    private void ensureLeaderOrAdmin(ExplorationDtos.ExplorationResponse exploration, UserPrincipal actor) {
        boolean isLeader = exploration.leaderId().equals(actor.getUserId());
        boolean isPrivileged = actor.hasRole("Moderator") || actor.hasRole("Administrator");
        if (!isLeader && !isPrivileged) {
            throw ApiException.forbidden("Only the exploration leader or a moderator/administrator can manage participants");
        }
    }
}
