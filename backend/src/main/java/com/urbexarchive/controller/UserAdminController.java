package com.urbexarchive.controller;

import com.urbexarchive.dto.UserDtos;
import com.urbexarchive.service.UserAdminService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
public class UserAdminController {

    private final UserAdminService userAdminService;

    public UserAdminController(UserAdminService userAdminService) {
        this.userAdminService = userAdminService;
    }

    @GetMapping("/roles")
    public ResponseEntity<List<UserDtos.RoleResponse>> listRoles() {
        return ResponseEntity.ok(userAdminService.listRoles());
    }

    @GetMapping("/users")
    @PreAuthorize("hasRole('ADMINISTRATOR')")
    public ResponseEntity<List<UserDtos.UserSummaryResponse>> listUsers() {
        return ResponseEntity.ok(userAdminService.listUsers());
    }

    @PostMapping("/users/{userId}/roles")
    @PreAuthorize("hasRole('ADMINISTRATOR')")
    public ResponseEntity<Void> assignRole(
            @PathVariable Integer userId,
            @Valid @RequestBody UserDtos.AssignRoleRequest body
    ) {
        userAdminService.assignRole(userId, body.roleId());
        return ResponseEntity.status(HttpStatus.NO_CONTENT).build();
    }

    @DeleteMapping("/users/{userId}/roles/{roleId}")
    @PreAuthorize("hasRole('ADMINISTRATOR')")
    public ResponseEntity<Void> removeRole(
            @PathVariable Integer userId,
            @PathVariable Integer roleId
    ) {
        userAdminService.removeRole(userId, roleId);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/users/{userId}/organization")
    @PreAuthorize("hasRole('ADMINISTRATOR')")
    public ResponseEntity<Void> updateUserOrganization(
            @PathVariable Integer userId,
            @RequestBody UserDtos.UpdateUserOrganizationRequest body
    ) {
        userAdminService.updateUserOrganization(userId, body.organizationId());
        return ResponseEntity.noContent().build();
    }
}
