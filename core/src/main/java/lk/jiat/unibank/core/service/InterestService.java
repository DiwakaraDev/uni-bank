package lk.jiat.unibank.core.service;

import jakarta.ejb.Remote;
import lk.jiat.unibank.core.dto.ResponsDTO;

@Remote
public interface InterestService {
    ResponsDTO calculateAndApplyMonthlyInterest();
} 