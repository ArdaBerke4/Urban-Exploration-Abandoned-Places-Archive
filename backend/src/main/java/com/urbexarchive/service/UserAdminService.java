package com.urbexarchive.service;

import com.urbexarchive.dto.UserDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class UserAdminService {

    private final UserRepository userRepository;

    public UserAdminService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public List<UserDtos.RoleResponse> listRoles() {
        return userRepository.findAllRoles();
    }

    @Transactional(readOnly = true)
    public List<UserDtos.UserSummaryResponse> listUsers() {
        return userRepository.findAllUsers();
    }

    @Transactional
    public void assignRole(Integer userId, Integer roleId) {
        if (!userRepository.existsById(userId)) {
            throw ApiException.notFound("User not found: " + userId);
        }
        if (!userRepository.roleExists(roleId)) {
            throw ApiException.notFound("Role not found: " + roleId);
        }
        userRepository.assignRole(userId, roleId);
    }

    @Transactional
    public void removeRole(Integer userId, Integer roleId) {
        if (!userRepository.existsById(userId)) {
            throw ApiException.notFound("User not found: " + userId);
        }
        if (userRepository.countRolesByUserId(userId) <= 1) {
            throw ApiException.badRequest("A user must retain at least one role");
        }
        int removed = userRepository.removeRole(userId, roleId);
        if (removed == 0) {
            throw ApiException.notFound("User does not hold the specified role");
        }
    }

    @Transactional
    public void updateUserOrganization(Integer userId, Integer organizationId) {
        if (!userRepository.existsById(userId)) {
            throw ApiException.notFound("User not found: " + userId);
        }
        userRepository.updateOrganizationAffiliation(userId, organizationId);
    }
}
