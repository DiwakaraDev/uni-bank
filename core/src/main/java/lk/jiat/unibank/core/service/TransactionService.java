package lk.jiat.unibank.core.service;

import jakarta.ejb.Remote;
import lk.jiat.unibank.core.dto.ResponsDTO;
import lk.jiat.unibank.core.model.Transaction;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Remote
public interface TransactionService {
    
    ResponsDTO processImmediateTransfer(Long fromAccountId, Long toAccountId, BigDecimal amount, String description);
    
    ResponsDTO scheduleTransfer(Long fromAccountId, Long toAccountId, BigDecimal amount, String description, LocalDateTime scheduledTime);
    
    ResponsDTO cancelScheduledTransfer(Long transactionId);
    
    Transaction getTransactionById(Long transactionId);
    
    boolean validateTransfer(Long fromAccountId, Long toAccountId, BigDecimal amount);
}
