package lk.jiat.unibank.core.service;

import jakarta.ejb.Remote;
import lk.jiat.unibank.core.dto.DashboardResponse;

@Remote
public interface DashboardService {
    DashboardResponse getDashboardData(Long userId, Long accountId);
} 