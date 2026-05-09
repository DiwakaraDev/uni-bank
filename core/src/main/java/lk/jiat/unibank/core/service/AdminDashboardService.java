package lk.jiat.unibank.core.service;

import jakarta.ejb.Remote;
import lk.jiat.unibank.core.dto.AdminDashboardResponse;

@Remote
public interface AdminDashboardService {
    AdminDashboardResponse getDashboardData();
}
