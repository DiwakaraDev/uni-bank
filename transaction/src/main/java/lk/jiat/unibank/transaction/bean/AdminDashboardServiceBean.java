package lk.jiat.unibank.transaction.bean;

import jakarta.ejb.Remote;
import jakarta.ejb.Stateless;
import jakarta.persistence.*;
import jakarta.persistence.PersistenceContext;
import lk.jiat.unibank.core.dto.AdminDashboardResponse;
import lk.jiat.unibank.core.service.AdminDashboardService;
import lk.jiat.unibank.core.enums.UserStatus;
import lk.jiat.unibank.core.enums.AccountStatus;

import java.math.BigDecimal;

@Stateless
@Remote(AdminDashboardService.class)
public class AdminDashboardServiceBean implements AdminDashboardService {

    @PersistenceContext
    private EntityManager em;

    @Override
    public AdminDashboardResponse getDashboardData() {
        TypedQuery<Long> userQuery = em.createQuery("SELECT COUNT(u) FROM User u", Long.class);
        int totalUsers = userQuery.getSingleResult().intValue();

        TypedQuery<Long> pendingUsersQuery = em.createQuery("SELECT COUNT(u) FROM User u WHERE u.status = :status", Long.class);
        pendingUsersQuery.setParameter("status", UserStatus.PENDING);
        int pendingUsers = pendingUsersQuery.getSingleResult().intValue();

        TypedQuery<Long> accountQuery = em.createQuery("SELECT COUNT(a) FROM Account a", Long.class);
        int totalAccounts = accountQuery.getSingleResult().intValue();

        TypedQuery<Long> pendingAccountsQuery = em.createQuery("SELECT COUNT(a) FROM Account a WHERE a.status = :status", Long.class);
        pendingAccountsQuery.setParameter("status", AccountStatus.PENDING);
        int pendingAccounts = pendingAccountsQuery.getSingleResult().intValue();

        TypedQuery<BigDecimal> balanceQuery = em.createQuery("SELECT SUM(a.balance) FROM Account a", BigDecimal.class);
        BigDecimal totalBalanceResult = balanceQuery.getSingleResult();
        double totalBalance = (totalBalanceResult != null) ? totalBalanceResult.doubleValue() : 0.0;

        TypedQuery<Long> transactionQuery = em.createQuery("SELECT COUNT(t) FROM Transaction t", Long.class);
        int totalTransactions = transactionQuery.getSingleResult().intValue();

        return new AdminDashboardResponse(totalUsers, totalAccounts, totalBalance, totalTransactions, pendingUsers, pendingAccounts);
    }
}
