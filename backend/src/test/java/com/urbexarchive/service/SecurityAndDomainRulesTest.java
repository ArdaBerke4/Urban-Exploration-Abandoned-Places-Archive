package com.urbexarchive.service;

import com.urbexarchive.config.AppProperties;
import com.urbexarchive.dto.MediaDtos;
import com.urbexarchive.dto.PlaceDtos;
import com.urbexarchive.dto.RestorationDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.LocationTagRepository;
import com.urbexarchive.repository.MediaRepository;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.repository.RestorationRepository;
import com.urbexarchive.repository.UserRepository;
import com.urbexarchive.security.UserPrincipal;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.web.MockMultipartFile;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class SecurityAndDomainRulesTest {

    @Mock PlaceRepository placeRepository;
    @Mock LocationTagRepository locationTagRepository;
    @Mock MediaRepository mediaRepository;
    @Mock RestorationRepository restorationRepository;
    @Mock UserRepository userRepository;

    @Test
    void roundsCoordinatesForGuestsOnProtectedHeritagePlaces() {
        PlaceService service = new PlaceService(placeRepository, locationTagRepository);
        PlaceRepository.PlaceRow row = new PlaceRepository.PlaceRow(
                1, "Historic Mill", "desc", 1912, 1988,
                new BigDecimal("38.438219"), new BigDecimal("27.148912"), true,
                1, "Turkey", "Izmir", "Konak",
                2, 3, 1, "protected_heritage", "Heritage Board", 0, 0, null
        );
        when(placeRepository.findDetailById(1, false)).thenReturn(Optional.of(row));
        when(locationTagRepository.findTagsByPlaceId(1)).thenReturn(List.of());

        PlaceDtos.PlaceDetailResponse guestView = service.getPlaceDetail(1, false);
        assertThat(guestView.coordinatesApproximate()).isTrue();
        assertThat(guestView.latitude()).isEqualByComparingTo("38.44");
        assertThat(guestView.longitude()).isEqualByComparingTo("27.15");

        PlaceDtos.PlaceDetailResponse authView = service.getPlaceDetail(1, true);
        assertThat(authView.coordinatesApproximate()).isFalse();
        assertThat(authView.latitude()).isEqualByComparingTo("38.438219");
        assertThat(authView.longitude()).isEqualByComparingTo("27.148912");
    }

    @Test
    void blocksInvalidMediaUrlSchemesAndFakeImagePayloads() {
        AppProperties props = new AppProperties(
                null, null,
                new AppProperties.Media("./target/test-uploads", 10_485_760L, 52_428_800L),
                null, null
        );
        MediaService mediaService = new MediaService(mediaRepository, placeRepository, props);
        UserPrincipal explorer = new UserPrincipal(1, "exp", "e@x.com", "h", null, Set.of("Explorer"));
        when(placeRepository.existsActiveById(1)).thenReturn(true);

        // Reject javascript: XSS URI
        assertThatThrownBy(() -> mediaService.addMediaByUrl(
                1, new MediaDtos.CreateMediaUrlRequest("photo", "javascript:alert(1)", null, null), explorer))
                .isInstanceOf(ApiException.class)
                .hasMessageContaining("http or https");

        // Reject localhost SSRF URI
        assertThatThrownBy(() -> mediaService.addMediaByUrl(
                1, new MediaDtos.CreateMediaUrlRequest("photo", "http://127.0.0.1:5432/secret", null, null), explorer))
                .isInstanceOf(ApiException.class);

        // Reject spoofed file with invalid magic bytes
        MockMultipartFile spoofed = new MockMultipartFile(
                "file", "evil.jpg", "image/jpeg", "<html><script>alert(1)</script></html>".getBytes());
        assertThatThrownBy(() -> mediaService.uploadMediaFile(1, spoofed, null, "test", explorer))
                .isInstanceOf(ApiException.class)
                .hasMessageContaining("Unsupported file type");
    }

    @Test
    void enforcesOrgRepresentativeOwnershipAndCompletedEndDate() {
        RestorationService service = new RestorationService(restorationRepository, placeRepository, userRepository);
        UserPrincipal orgRep = new UserPrincipal(
                5, "rep1", "rep@org1.org", "h", 10, Set.of("Organization Representative"));

        when(placeRepository.existsActiveById(1)).thenReturn(true);
        when(restorationRepository.findOrganizationById(20)).thenReturn(
                Optional.of(new RestorationDtos.OrganizationResponse(20, "Other Org", "ngo", null)));

        // C-17: Org Rep affiliated with org 10 cannot create project for org 20
        RestorationDtos.CreateRestorationProjectRequest otherOrgReq = new RestorationDtos.CreateRestorationProjectRequest(
                20, null, "Roof Repair", LocalDate.of(2026, 1, 1), null, "planned", null);
        assertThatThrownBy(() -> service.createProject(1, otherOrgReq, orgRep))
                .isInstanceOf(ApiException.class)
                .hasMessageContaining("C-17");

        // C-12: Completed project without endDate must be rejected
        RestorationDtos.CreateRestorationProjectRequest noEndReq = new RestorationDtos.CreateRestorationProjectRequest(
                10, null, "Roof Repair", LocalDate.of(2026, 1, 1), null, "completed", null);
        assertThatThrownBy(() -> service.createProject(1, noEndReq, orgRep))
                .isInstanceOf(ApiException.class)
                .hasMessageContaining("C-12");
    }
}
