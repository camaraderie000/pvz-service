package com.example.pvz.service;

import com.example.pvz.api.ApiException;
import com.example.pvz.domain.Reception;
import com.example.pvz.metrics.BusinessMetrics;
import com.example.pvz.repo.PvzRepository;
import com.example.pvz.repo.ReceptionRepository;

import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ReceptionService {
    private final PvzRepository pvz;
    private final ReceptionRepository receptions;
    private final BusinessMetrics metrics;

    @Transactional
    public Reception open(UUID pvzId) {
        if (!pvz.existsById(pvzId))
            throw new ApiException(HttpStatus.NOT_FOUND, "ПВЗ не найден");
        Reception r = receptions.insertOpen(pvzId)
                .orElseThrow(() -> new ApiException(HttpStatus.CONFLICT, "приёмка уже открыта"));
        metrics.receptionCreated();
        return r;
    }

    @Transactional
    public Reception close(UUID pvzId) {
        return receptions.close(pvzId)
                .orElseThrow(() -> new ApiException(HttpStatus.CONFLICT, "нет открытой приёмки"));
    }
}