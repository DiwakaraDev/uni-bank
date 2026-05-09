package lk.jiat.unibank.transaction.bean;

import jakarta.ejb.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import jakarta.annotation.Resource;
import lk.jiat.unibank.core.dto.ResponsDTO;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.model.Transaction;
import lk.jiat.unibank.core.service.TransactionService;
import lk.jiat.unibank.core.util.TransactionUtil;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.logging.Level;
import java.util.logging.Logger;

@Stateless
@TransactionAttribute(TransactionAttributeType.REQUIRED)
public class TransactionServiceBean implements TransactionService {
    
    private static final Logger LOGGER = Logger.getLogger(TransactionServiceBean.class.getName());
    
    @PersistenceContext(unitName = "UniBankPU")
    private EntityManager entityManager;
    
    @Resource
    private TimerService timerService;
    
    @Override
    public ResponsDTO processImmediateTransfer(Long fromAccountId, Long toAccountId, BigDecimal amount, String description) {
        try {
            if (!validateTransfer(fromAccountId, toAccountId, amount)) {
                return new ResponsDTO(false, "Invalid transfer parameters", "INVALID_TRANSFER");
            }
            
            Account fromAccount = entityManager.find(Account.class, fromAccountId);
            Account toAccount = entityManager.find(Account.class, toAccountId);
            
            String referenceNumber = TransactionUtil.generateReferenceNumber();
            
            fromAccount.setBalance(fromAccount.getBalance().subtract(amount));
            entityManager.merge(fromAccount);
            
            Transaction debitTx = new Transaction();
            debitTx.setAccount(fromAccount);
            debitTx.setAmount(amount);
            debitTx.setType("DEBIT");
            debitTx.setDescription(description);
            debitTx.setStatus("COMPLETED");
            debitTx.setTimestamp(LocalDateTime.now());
            debitTx.setReferenceNumber(referenceNumber);
            entityManager.persist(debitTx);
            
            toAccount.setBalance(toAccount.getBalance().add(amount));
            entityManager.merge(toAccount);
            
            Transaction creditTx = new Transaction();
            creditTx.setAccount(toAccount);
            creditTx.setAmount(amount);
            creditTx.setType("CREDIT");
            creditTx.setDescription(description);
            creditTx.setStatus("COMPLETED");
            creditTx.setTimestamp(LocalDateTime.now());
            creditTx.setReferenceNumber(referenceNumber);
            entityManager.persist(creditTx);
            
            return new ResponsDTO(true, "Transfer completed successfully");
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error processing immediate transfer", e);
            return new ResponsDTO(false, "Transfer failed: " + e.getMessage(), "TRANSFER_ERROR");
        }
    }
    
    @Override
    public ResponsDTO scheduleTransfer(Long fromAccountId, Long toAccountId, BigDecimal amount, String description, LocalDateTime scheduledTime) {
        try {
            if (!validateTransfer(fromAccountId, toAccountId, amount)) {
                return new ResponsDTO(false, "Invalid transfer parameters", "INVALID_TRANSFER");
            }
            
            if (scheduledTime.isBefore(LocalDateTime.now())) {
                return new ResponsDTO(false, "Scheduled time must be in the future", "INVALID_TIME");
            }
            
            Transaction scheduledTx = new Transaction();
            scheduledTx.setAccount(entityManager.find(Account.class, fromAccountId));
            scheduledTx.setAmount(amount);
            scheduledTx.setType("SCHEDULED_DEBIT");
            scheduledTx.setDescription("Transfer to AccountID: " + toAccountId + (description != null && !description.trim().isEmpty() ? " - " + description : ""));
            scheduledTx.setStatus("PENDING");
            scheduledTx.setTimestamp(scheduledTime);
            
            entityManager.persist(scheduledTx);
            entityManager.flush();
            
            Long transactionId = scheduledTx.getId();
            if (transactionId == null) {
                throw new IllegalStateException("Failed to generate transaction ID");
            }
            
            TimerConfig timerConfig = new TimerConfig();
            timerConfig.setInfo(transactionId);
            timerConfig.setPersistent(true);
            
            timerService.createSingleActionTimer(
                java.util.Date.from(scheduledTime.atZone(java.time.ZoneId.systemDefault()).toInstant()),
                timerConfig
            );
            
            return new ResponsDTO(true, "Transfer scheduled successfully");
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error scheduling transfer", e);
            return new ResponsDTO(false, "Failed to schedule transfer: " + e.getMessage(), "SCHEDULE_ERROR");
        }
    }
    
    @Override
    public ResponsDTO cancelScheduledTransfer(Long transactionId) {
        try {
            Transaction transaction = getTransactionById(transactionId);
            if (transaction == null) {
                return new ResponsDTO(false, "Transaction not found", "NOT_FOUND");
            }
            
            if (!"PENDING".equals(transaction.getStatus())) {
                return new ResponsDTO(false, "Only pending transactions can be cancelled", "INVALID_STATUS");
            }
            
            for (Timer timer : timerService.getTimers()) {
                if (transactionId.equals(timer.getInfo())) {
                    timer.cancel();
                    break;
                }
            }
            
            transaction.setStatus("CANCELLED");
            entityManager.merge(transaction);
            
            return new ResponsDTO(true, "Transfer cancelled successfully");
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error cancelling scheduled transfer", e);
            return new ResponsDTO(false, "Failed to cancel transfer: " + e.getMessage(), "CANCEL_ERROR");
        }
    }
    
    @Override
    public Transaction getTransactionById(Long transactionId) {
        return entityManager.find(Transaction.class, transactionId);
    }
    
    @Override
    public boolean validateTransfer(Long fromAccountId, Long toAccountId, BigDecimal amount) {
        try {
            LOGGER.log(Level.INFO, "Validating transfer - From: {0}, To: {1}, Amount: {2}", 
                new Object[]{fromAccountId, toAccountId, amount});

            if (fromAccountId == null || toAccountId == null || amount == null) {
                LOGGER.log(Level.WARNING, "Transfer validation failed: One or more parameters are null");
                return false;
            }
            
            if (fromAccountId.equals(toAccountId)) {
                LOGGER.log(Level.WARNING, "Transfer validation failed: Source and destination accounts are the same");
                return false;
            }
            
            if (amount.compareTo(BigDecimal.ZERO) <= 0) {
                LOGGER.log(Level.WARNING, "Transfer validation failed: Invalid amount - {0}", amount);
                return false;
            }
            
            Account fromAccount = entityManager.find(Account.class, fromAccountId);
            Account toAccount = entityManager.find(Account.class, toAccountId);
            
            if (fromAccount == null) {
                LOGGER.log(Level.WARNING, "Transfer validation failed: Source account not found - {0}", fromAccountId);
                return false;
            }
            
            if (toAccount == null) {
                LOGGER.log(Level.WARNING, "Transfer validation failed: Destination account not found - {0}", toAccountId);
                return false;
            }
            
            boolean hasSufficientBalance = fromAccount.getBalance().compareTo(amount) >= 0;
            if (!hasSufficientBalance) {
                LOGGER.log(Level.WARNING, "Transfer validation failed: Insufficient balance - Available: {0}, Required: {1}", 
                    new Object[]{fromAccount.getBalance(), amount});
            }
            
            return hasSufficientBalance;
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error validating transfer", e);
            return false;
        }
    }
    
    @Timeout
    public void executeScheduledTransfer(Timer timer) {
        Long transactionId = (Long) timer.getInfo();
        try {
            Transaction scheduledTx = getTransactionById(transactionId);
            if (scheduledTx == null || !"PENDING".equals(scheduledTx.getStatus())) {
                return;
            }
            
            String description = scheduledTx.getDescription();
            Long toAccountId = extractToAccountId(description);
            
            ResponsDTO result = processImmediateTransfer(
                scheduledTx.getAccount().getId(),
                toAccountId,
                scheduledTx.getAmount(),
                description
            );
            
            scheduledTx.setStatus(result.isSuccess() ? "COMPLETED" : "FAILED");
            entityManager.merge(scheduledTx);
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error executing scheduled transfer", e);
        }
    }
    
    private Long extractToAccountId(String description) {
        try {
            if (description == null || !description.contains("Transfer to AccountID:")) {
                LOGGER.log(Level.WARNING, "Invalid description format. Expected format: 'Transfer to AccountID: [id]'");
                return null;
            }
            
            String[] parts = description.split("AccountID:");
            if (parts.length > 1) {
                String idPart = parts[1].trim();
                // Extract just the number part if there's additional description
                if (idPart.contains(" - ")) {
                    idPart = idPart.split(" - ")[0].trim();
                }
                return Long.parseLong(idPart);
            }
            LOGGER.log(Level.WARNING, "Could not find account ID in description");
            return null;
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Failed to extract account ID from description", e);
            return null;
        }
    }
}
