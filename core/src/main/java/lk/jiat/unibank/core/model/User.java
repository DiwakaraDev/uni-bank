package lk.jiat.unibank.core.model;

import jakarta.persistence.*;
import lk.jiat.unibank.core.enums.UserRole;
import lk.jiat.unibank.core.enums.UserStatus;
import lk.jiat.unibank.core.util.PasswordUtil;


import java.io.Serializable;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Entity
@Table(name = "users")
@NamedQueries({
        @NamedQuery(
                name = "User.findByEmail",
                query = "SELECT u FROM User u WHERE u.email = :email"
        ),
        @NamedQuery(
                name = "User.findByUsername",
                query = "SELECT u FROM User u WHERE u.username = :username"
        ),
        @NamedQuery(
                name = "User.findByNationalId",
                query = "SELECT u FROM User u WHERE u.nationalId = :nationalId"
        ),
        @NamedQuery(
                name = "User.validateCredentials",
                query = "SELECT u FROM User u WHERE u.email = :email AND u.status = :status"
        )
})
public class User implements Serializable {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "first_name", nullable = false, length = 50)
    private String firstName;

    @Column(name = "last_name", nullable = false, length = 50)
    private String lastName;

    @Column(name = "email", nullable = false, unique = true, length = 100)
    private String email;

    @Column(name = "username", nullable = false, unique = true, length = 50)
    private String username;

    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;

    @Column(name = "phone", nullable = true, length = 15)  // Made nullable for admin users
    private String phone;

    @Column(name = "date_of_birth", nullable = true)  // Made nullable for admin users
    private LocalDate dateOfBirth;

    @Column(name = "national_id", nullable = true, unique = true, length = 12)  // Made nullable for admin users
    private String nationalId;

    @Column(name = "address_line1", nullable = true, length = 255)  // Made nullable for admin users
    private String addressLine1;

    @Column(name = "address_line2", length = 255)
    private String addressLine2;

    @Column(name = "zip_code", nullable = true, length = 10)  // Made nullable for admin users
    private String zipCode;

    @Column(name = "occupation", nullable = true, length = 100)  // Made nullable for admin users
    private String occupation;

    @Enumerated(EnumType.STRING)
    @Column(name = "user_role", nullable = false)
    private UserRole userRole = UserRole.USER;  // Default to USER, can be changed to ADMIN

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false)
    private UserStatus status = UserStatus.PENDING;

    @Column(name = "security_question", nullable = true, length = 200)  // Made nullable for admin users
    private String securityQuestion;

    @Column(name = "security_answer_hash", nullable = true, length = 255)  // Made nullable for admin users
    private String securityAnswerHash;

    @Column(name = "terms_accepted", nullable = false)
    private boolean termsAccepted = false;

    @Column(name = "marketing_opt_in", nullable = false)
    private boolean marketingOptIn = false;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @Column(name = "last_login")
    private LocalDateTime lastLogin;

    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<Account> accounts;

    public User() {}

    public User(String firstName, String lastName, String email, String username,
                String password, String phone, LocalDate dateOfBirth, String nationalId) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.username = username;
        this.passwordHash = PasswordUtil.hashPassword(password);
        this.phone = phone;
        this.dateOfBirth = dateOfBirth;
        this.nationalId = nationalId;
    }

    public User(String firstName, String lastName, String email, String username, String password) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.username = username;
        this.passwordHash = PasswordUtil.hashPassword(password);
        this.userRole = UserRole.ADMIN;
        this.status = UserStatus.ACTIVE;  // Admins are active by default
        this.termsAccepted = true;  // Admins accept terms by default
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

    public void setPassword(String password) {
        if (password == null || password.trim().isEmpty()) {
            throw new IllegalArgumentException("Password cannot be null or empty");
        }

        if (!PasswordUtil.isPasswordValid(password)) {
            throw new IllegalArgumentException("Password does not meet security requirements");
        }

        this.passwordHash = PasswordUtil.hashPassword(password);
    }

    public boolean validatePassword(String password) {
        if (password == null || this.passwordHash == null) {
            return false;
        }
        return PasswordUtil.verifyPassword(password, this.passwordHash);
    }

    public void setSecurityAnswer(String answer) {
        if (answer == null || answer.trim().isEmpty()) {
            throw new IllegalArgumentException("Security answer cannot be null or empty");
        }
        this.securityAnswerHash = PasswordUtil.hashPassword(answer.toLowerCase().trim());
    }

    public boolean validateSecurityAnswer(String answer) {
        if (answer == null || this.securityAnswerHash == null) {
            return false;
        }
        return PasswordUtil.verifyPassword(answer.toLowerCase().trim(), this.securityAnswerHash);
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public LocalDate getDateOfBirth() { return dateOfBirth; }
    public void setDateOfBirth(LocalDate dateOfBirth) { this.dateOfBirth = dateOfBirth; }

    public String getNationalId() { return nationalId; }
    public void setNationalId(String nationalId) { this.nationalId = nationalId; }

    public String getAddressLine1() { return addressLine1; }
    public void setAddressLine1(String addressLine1) { this.addressLine1 = addressLine1; }

    public String getAddressLine2() { return addressLine2; }
    public void setAddressLine2(String addressLine2) { this.addressLine2 = addressLine2; }

    public String getZipCode() { return zipCode; }
    public void setZipCode(String zipCode) { this.zipCode = zipCode; }

    public String getOccupation() { return occupation; }
    public void setOccupation(String occupation) { this.occupation = occupation; }

    public UserRole getUserRole() { return userRole; }
    public void setUserRole(UserRole userRole) { this.userRole = userRole; }

    public UserStatus getStatus() { return status; }
    public void setStatus(UserStatus status) { this.status = status; }

    public String getSecurityQuestion() { return securityQuestion; }
    public void setSecurityQuestion(String securityQuestion) { this.securityQuestion = securityQuestion; }

    public String getSecurityAnswerHash() { return securityAnswerHash; }
    public void setSecurityAnswerHash(String securityAnswerHash) { this.securityAnswerHash = securityAnswerHash; }

    public boolean isTermsAccepted() { return termsAccepted; }
    public void setTermsAccepted(boolean termsAccepted) { this.termsAccepted = termsAccepted; }

    public boolean isMarketingOptIn() { return marketingOptIn; }
    public void setMarketingOptIn(boolean marketingOptIn) { this.marketingOptIn = marketingOptIn; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public LocalDateTime getLastLogin() {
        return lastLogin;
    }

    public void setLastLogin(LocalDateTime lastLogin) {
        this.lastLogin = lastLogin;
    }

    public boolean isAdmin() {
        return this.userRole == UserRole.ADMIN;
    }

    public List<Account> getAccounts() { return accounts; }
    public void setAccounts(List<Account> accounts) { this.accounts = accounts; }

    @Override
    public String toString() {
        return "User{" +
                "id=" + id +
                ", firstName='" + firstName + '\'' +
                ", lastName='" + lastName + '\'' +
                ", email='" + email + '\'' +
                ", username='" + username + '\'' +
                ", userRole=" + userRole +
                ", status=" + status +
                '}';
    }
}
