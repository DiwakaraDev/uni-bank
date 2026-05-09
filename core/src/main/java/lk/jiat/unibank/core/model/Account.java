package lk.jiat.unibank.core.model;

import jakarta.persistence.Entity;
import jakarta.persistence.*;
import lk.jiat.unibank.core.enums.AccountStatus;
import lk.jiat.unibank.core.enums.AccountType;
import lk.jiat.unibank.core.enums.IncomeRange;


import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "accounts")
@NamedQueries({
        @NamedQuery(
                name = "Account.findByAccountNumber",
                query = "SELECT a FROM Account a WHERE a.accountNumber = :accountNumber"
        ),
        @NamedQuery(
                name = "Account.findByUserId",
                query = "SELECT a FROM Account a WHERE a.user.id = :userId"
        ),
        @NamedQuery(
                name = "Account.findActiveAccounts",
                query = "SELECT a FROM Account a WHERE a.status = :status"
        ),
        @NamedQuery(
                name = "Account.countByAccountNumber",
                query = "SELECT COUNT(a) FROM Account a WHERE a.accountNumber = :accountNumber"
        )
})
public class Account implements Serializable {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "account_number", nullable = false, unique = true, length = 10)
    private String accountNumber;

    @Enumerated(EnumType.STRING)
    @Column(name = "account_type", nullable = false)
    private AccountType accountType;

    @Column(name = "balance", nullable = false, precision = 15, scale = 2)
    private BigDecimal balance;

    @Column(name = "initial_deposit", nullable = false, precision = 15, scale = 2)
    private BigDecimal initialDeposit;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false)
    private AccountStatus status = AccountStatus.PENDING;

    @Enumerated(EnumType.STRING)
    @Column(name = "monthly_income", nullable = false)
    private IncomeRange monthlyIncome;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "branch_id", nullable = false)
    private Branch branch;

    // Constructors
    public Account() {}

    public Account(String accountNumber, AccountType accountType, BigDecimal initialDeposit,
                   IncomeRange monthlyIncome, User user, Branch branch) {
        this.accountNumber = accountNumber;
        this.accountType = accountType;
        this.balance = initialDeposit;
        this.initialDeposit = initialDeposit;
        this.monthlyIncome = monthlyIncome;
        this.user = user;
        this.branch = branch;
    }

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getAccountNumber() { return accountNumber; }
    public void setAccountNumber(String accountNumber) { this.accountNumber = accountNumber; }

    public AccountType getAccountType() { return accountType; }
    public void setAccountType(AccountType accountType) { this.accountType = accountType; }

    public BigDecimal getBalance() { return balance; }
    public void setBalance(BigDecimal balance) { this.balance = balance; }

    public BigDecimal getInitialDeposit() { return initialDeposit; }
    public void setInitialDeposit(BigDecimal initialDeposit) { this.initialDeposit = initialDeposit; }

    public AccountStatus getStatus() { return status; }
    public void setStatus(AccountStatus status) { this.status = status; }

    public IncomeRange getMonthlyIncome() { return monthlyIncome; }
    public void setMonthlyIncome(IncomeRange monthlyIncome) { this.monthlyIncome = monthlyIncome; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }

    public Branch getBranch() { return branch; }
    public void setBranch(Branch branch) { this.branch = branch; }
}
