package lk.jiat.unibank.transaction.bean;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import lk.jiat.unibank.core.dto.DashboardResponse;
import lk.jiat.unibank.core.dto.TransactionDTO;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.model.Branch;
import lk.jiat.unibank.core.service.DashboardService;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Stateless
public class DashboardServiceBean implements DashboardService {

    @PersistenceContext(unitName = "UniBankPU")
    private EntityManager entityManager;

    @Override
    public DashboardResponse getDashboardData(Long userId, Long accountId) {
        DashboardResponse response = new DashboardResponse();

        Account account = entityManager.find(Account.class, accountId);
        if (account == null) {
            throw new RuntimeException("Account not found");
        }

        Branch branch = account.getBranch();

        response.setAccountNumber(account.getAccountNumber());
        response.setAccountType(account.getAccountType().toString());
        response.setBranchName(branch != null ? branch.getName() : "N/A");
        response.setSwiftCode("UBKLKA22"); // Using a constant SWIFT code for the bank
        response.setTotalBalance(account.getBalance());

        LocalDateTime oneMonthAgo = LocalDateTime.now().minusMonths(1);
        
        TypedQuery<BigDecimal> incomeQuery = entityManager.createQuery(
            "SELECT COALESCE(SUM(t.amount), 0) FROM Transaction t " +
            "WHERE t.account.id = :accountId " +
            "AND t.type = 'CREDIT' " +
            "AND t.timestamp >= :startDate",
            BigDecimal.class
        );
        incomeQuery.setParameter("accountId", accountId);
        incomeQuery.setParameter("startDate", oneMonthAgo);
        response.setMonthlyIncome(incomeQuery.getSingleResult());

        TypedQuery<BigDecimal> expensesQuery = entityManager.createQuery(
            "SELECT COALESCE(SUM(t.amount), 0) FROM Transaction t " +
            "WHERE t.account.id = :accountId " +
            "AND t.type = 'DEBIT' " +
            "AND t.timestamp >= :startDate",
            BigDecimal.class
        );
        expensesQuery.setParameter("accountId", accountId);
        expensesQuery.setParameter("startDate", oneMonthAgo);
        response.setMonthlyExpenses(expensesQuery.getSingleResult());

        // Get recent transactions
        TypedQuery<Object[]> transactionsQuery = entityManager.createQuery(
            "SELECT t.id, t.description, t.amount, t.timestamp, t.type " +
            "FROM Transaction t " +
            "WHERE t.account.id = :accountId " +
            "AND t.type IN ('DEBIT', 'CREDIT') " +
            "ORDER BY t.timestamp DESC",
            Object[].class
        );
        transactionsQuery.setParameter("accountId", accountId);
        transactionsQuery.setMaxResults(5); // Limit to 5 recent transactions

        List<TransactionDTO> recentTransactions = new ArrayList<>();
        for (Object[] row : transactionsQuery.getResultList()) {
            TransactionDTO dto = new TransactionDTO();
            dto.setId((Long) row[0]);
            dto.setDescription((String) row[1]);
            dto.setAmount((BigDecimal) row[2]);
            dto.setTimestamp((LocalDateTime) row[3]);
            dto.setType((String) row[4]);
            recentTransactions.add(dto);
        }
        response.setRecentTransactions(recentTransactions);

        return response;
    }
} 