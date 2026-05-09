package lk.jiat.unibank.transaction.bean;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.Resource;
import jakarta.ejb.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import lk.jiat.unibank.core.dto.ResponsDTO;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.model.InterestRate;
import lk.jiat.unibank.core.model.Transaction;
import lk.jiat.unibank.core.service.InterestService;
import lk.jiat.unibank.core.enums.AccountStatus;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@Stateless
@Remote(InterestService.class)
public class InterestServiceBean implements InterestService {
    
    private static final Logger LOGGER = Logger.getLogger(InterestServiceBean.class.getName());
    
    @PersistenceContext(unitName = "UniBankPU")
    private EntityManager entityManager;

    @Override
    public ResponsDTO calculateAndApplyMonthlyInterest() {
        return processMonthlyInterest();
    }

    @Schedule(dayOfMonth = "1", hour = "0", minute = "0", persistent = false)
    private void automaticMonthlyInterest() {
        LOGGER.info("Automatic monthly interest calculation triggered");
        processMonthlyInterest();
    }

    private ResponsDTO processMonthlyInterest() {
        try {
            LOGGER.info("Starting monthly interest calculation and application");
            
            TypedQuery<Account> accountQuery = entityManager.createQuery(
                "SELECT a FROM Account a WHERE a.status = :status", Account.class);
            accountQuery.setParameter("status", AccountStatus.ACTIVE);
            List<Account> activeAccounts = accountQuery.getResultList();
            
            int processedAccounts = 0;
            int failedAccounts = 0;
            
            for (Account account : activeAccounts) {
                try {
                    TypedQuery<InterestRate> rateQuery = entityManager.createNamedQuery(
                        "InterestRate.findByAccountType", InterestRate.class);
                    rateQuery.setParameter("accountType", account.getAccountType());
                    List<InterestRate> rates = rateQuery.getResultList();
                    
                    if (rates.isEmpty()) {
                        LOGGER.warning("No interest rate found for account type: " + account.getAccountType());
                        failedAccounts++;
                        continue;
                    }
                    
                    InterestRate rate = rates.get(0);
                    
                    if (account.getBalance().compareTo(rate.getMinimumBalance()) < 0) {
                        LOGGER.info("Account " + account.getAccountNumber() + 
                            " does not meet minimum balance requirement for interest");
                        continue;
                    }
                    
                    BigDecimal monthlyRate = rate.getRate().divide(new BigDecimal("12"), 4, RoundingMode.HALF_UP);
                    BigDecimal interestAmount = account.getBalance()
                        .multiply(monthlyRate)
                        .divide(new BigDecimal("100"), 2, RoundingMode.HALF_UP);
                    
                    Transaction interestTx = new Transaction();
                    interestTx.setAccount(account);
                    interestTx.setAmount(interestAmount);
                    interestTx.setType("CREDIT");
                    interestTx.setDescription("Monthly Interest Credit");
                    interestTx.setStatus("COMPLETED");
                    interestTx.setTimestamp(LocalDateTime.now());
                    entityManager.persist(interestTx);
                    
                    account.setBalance(account.getBalance().add(interestAmount));
                    entityManager.merge(account);
                    
                    processedAccounts++;
                    LOGGER.info("Successfully processed interest for account: " + account.getAccountNumber());
                    
                } catch (Exception e) {
                    LOGGER.log(Level.SEVERE, "Error processing interest for account: " + 
                        account.getAccountNumber(), e);
                    failedAccounts++;
                }
            }
            
            String message = String.format("Interest calculation completed. Processed: %d, Failed: %d", 
                processedAccounts, failedAccounts);
            LOGGER.info(message);
            
            return new ResponsDTO(true, message);
            
        } catch (Exception e) {
            String errorMessage = "Error during interest calculation process";
            LOGGER.log(Level.SEVERE, errorMessage, e);
            return new ResponsDTO(false, errorMessage);
        }
    }
} 