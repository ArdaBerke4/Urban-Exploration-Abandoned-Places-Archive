package com.urbexarchive.service;

import com.urbexarchive.dto.LocationTagDtos;
import com.urbexarchive.repository.LocationTagRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class LocationTagService {

    private final LocationTagRepository repository;

    public LocationTagService(LocationTagRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<LocationTagDtos.LocationResponse> listLocations(String country, String city) {
        return repository.findAllLocations(country, city);
    }

    @Transactional
    public LocationTagDtos.LocationResponse createOrFindLocation(LocationTagDtos.LocationRequest request) {
        Integer id = repository.findOrCreateLocation(request.country(), request.city(), request.district());
        return repository.findLocationById(id).orElseThrow();
    }

    @Transactional(readOnly = true)
    public List<LocationTagDtos.TagResponse> listTags() {
        return repository.findAllTags();
    }

    @Transactional
    public LocationTagDtos.TagResponse createOrFindTag(LocationTagDtos.TagRequest request) {
        Integer id = repository.findOrCreateTag(request.tagName());
        return repository.findTagById(id).orElseThrow();
    }
}
