package lk.jiat.unibank.ejb.bean;

import lk.jiat.unibank.core.dto.RegistrationRequest;
import lk.jiat.unibank.core.dto.RegistrationResponse;
import lk.jiat.unibank.core.enums.AccountStatus;
import lk.jiat.unibank.core.enums.UserRole;
import lk.jiat.unibank.core.enums.UserStatus;
import lk.jiat.unibank.core.exception.RegistrationException;
import lk.jiat.unibank.core.exception.ValidationException;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.model.Branch;
import lk.jiat.unibank.core.model.User;
import lk.jiat.unibank.core.service.BranchService;
import lk.jiat.unibank.core.service.UserService;
import lk.jiat.unibank.core.util.PasswordUtil;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.security.PermitAll;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.EJB;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.NoResultException;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@Stateless
public class UserRegistrationBean implements UserService {

    private static final Logger LOGGER = Logger.getLogger(UserRegistrationBean.class.getName());

    @PersistenceContext
    private EntityManager entityManager;

    @EJB
    private BranchService branchService;

    @PostConstruct
    public void init() {
        try {
            TypedQuery<Long> query = entityManager.createQuery(
                    "SELECT COUNT(u) FROM User u WHERE u.userRole = :role",
                    Long.class);
            query.setParameter("role", UserRole.ADMIN);
            
            if (query.getSingleResult() == 0) {
                createDefaultAdmin();
            }
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error initializing admin user", e);
        }
    }

    private void createDefaultAdmin() {
        try {
            LOGGER.info("Creating default admin user...");
            
            User admin = new User(
                    "Admin",
                    "User",
                    "admin@unibank.com",
                    "admin",
                    "Admin@123"
            );
            
            admin.setUserRole(UserRole.ADMIN);
            admin.setStatus(UserStatus.ACTIVE);
            
            entityManager.persist(admin);
            entityManager.flush();
            
            LOGGER.info("Default admin user created successfully");
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to create default admin user", e);
        }
    }

    @Override
    @PermitAll
    public RegistrationResponse registerUser(RegistrationRequest request) throws RegistrationException {
        try {
            LOGGER.info("Starting user registration for email: " + request.getEmail());

            if (request == null) {
                throw new RegistrationException("Registration request cannot be null");
            }

            validateRegistrationRequest(request);

            if (emailExists(request.getEmail())) {
                throw new RegistrationException("Email already exists");
            }

            if (usernameExists(request.getUsername())) {
                throw new RegistrationException("Username already exists");
            }

            if (nationalIdExists(request.getNationalId())) {
                throw new RegistrationException("National ID already exists");
            }

            Branch branch = getBranchById(request.getBranchId());
            if (branch == null) {
                throw new RegistrationException("Selected branch not found");
            }

            User user = createUserFromRequest(request);
            entityManager.persist(user);
            entityManager.flush();

            Account account = createAccountForUser(user, request, branch);
            entityManager.persist(account);

            LOGGER.info("User registration completed successfully for: " + request.getEmail());

            return new RegistrationResponse(
                    true,
                    "Registration successful. Your account is pending approval.",
                    user.getId().toString(),
                    account.getAccountNumber(),
                    user.getUsername(),
                    user.getEmail()
            );

        } catch (RegistrationException e) {
            throw e;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Registration failed", e);
            throw new RegistrationException("Registration failed: " + e.getMessage(), e);
        }
    }

    @Override
    @PermitAll
    public boolean validate(String email, String password) {
        try {
            TypedQuery<User> query = entityManager.createNamedQuery("User.validateCredentials", User.class);
            query.setParameter("email", email);
            query.setParameter("status", UserStatus.ACTIVE);

            User user = query.getSingleResult();

            // Use BCrypt to verify password
            boolean isValid = user.validatePassword(password);

            if (isValid) {
                LOGGER.info("Password validation successful for user: " + email);
            } else {
                LOGGER.warning("Password validation failed for user: " + email);
            }

            return isValid;

        } catch (NoResultException e) {
            LOGGER.warning("User not found or inactive: " + email);
            return false;
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Error validating credentials for: " + email, e);
            return false;
        }
    }

    @Override
    @RolesAllowed({"ADMIN", "USER"})
    public User getUserByEmail(String email) throws ValidationException {
        try {
            TypedQuery<User> query = entityManager.createNamedQuery("User.findByEmail", User.class);
            query.setParameter("email", email);
            return query.getSingleResult();

        } catch (NoResultException e) {
            throw new ValidationException("User not found with email: " + email);
        }
    }

    @Override
    @RolesAllowed({"ADMIN", "USER"})
    public User getUserByUsername(String username) throws ValidationException {
        try {
            TypedQuery<User> query = entityManager.createNamedQuery("User.findByUsername", User.class);
            query.setParameter("username", username);
            return query.getSingleResult();

        } catch (NoResultException e) {
            throw new ValidationException("User not found with username: " + username);
        }
    }

    @Override
    @PermitAll
    public boolean emailExists(String email) {
        try {
            TypedQuery<Long> query = entityManager.createQuery(
                    "SELECT COUNT(u) FROM User u WHERE u.email = :email", Long.class);
            query.setParameter("email", email);
            return query.getSingleResult() > 0;
        } catch (Exception e) {
            return false;
        }
    }

    @Override
    @PermitAll
    public boolean usernameExists(String username) {
        try {
            TypedQuery<Long> query = entityManager.createQuery(
                    "SELECT COUNT(u) FROM User u WHERE u.username = :username", Long.class);
            query.setParameter("username", username);
            return query.getSingleResult() > 0;
        } catch (Exception e) {
            return false;
        }
    }

    @Override
    @PermitAll
    public boolean nationalIdExists(String nationalId) {
        try {
            TypedQuery<Long> query = entityManager.createQuery(
                    "SELECT COUNT(u) FROM User u WHERE u.nationalId = :nationalId", Long.class);
            query.setParameter("nationalId", nationalId);
            return query.getSingleResult() > 0;
        } catch (Exception e) {
            return false;
        }
    }

    @Override
    @RolesAllowed("ADMIN")
    public List<User> getUsersByStatus(String status, String searchTerm) throws ValidationException {
        try {
            StringBuilder queryBuilder = new StringBuilder("SELECT u FROM User u WHERE u.userRole != :adminRole");
            
            if (status != null && !status.equals("all")) {
                queryBuilder.append(" AND u.status = :status");
            }
            
            if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                queryBuilder.append(" AND (LOWER(u.firstName) LIKE LOWER(:searchTerm) " +
                        "OR LOWER(u.lastName) LIKE LOWER(:searchTerm) " +
                        "OR LOWER(u.email) LIKE LOWER(:searchTerm) " +
                        "OR LOWER(u.username) LIKE LOWER(:searchTerm))");
            }
            
            TypedQuery<User> query = entityManager.createQuery(queryBuilder.toString(), User.class);
            
            query.setParameter("adminRole", UserRole.ADMIN);
            
            if (status != null && !status.equals("all")) {
                query.setParameter("status", UserStatus.valueOf(status));
            }
            
            if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                query.setParameter("searchTerm", "%" + searchTerm.trim() + "%");
            }
            
            return query.getResultList();
            
        } catch (IllegalArgumentException e) {
            throw new ValidationException("Invalid status value: " + status);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error retrieving users by status", e);
            throw new ValidationException("Error retrieving users: " + e.getMessage());
        }
    }

    @Override
    @RolesAllowed("ADMIN")
    public User getUserById(String userId) throws ValidationException {
        try {
            Long id = Long.parseLong(userId);
            User user = entityManager.find(User.class, id);
            
            if (user == null) {
                throw new ValidationException("User not found with ID: " + userId);
            }
            
            return user;
            
        } catch (NumberFormatException e) {
            throw new ValidationException("Invalid user ID format: " + userId);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error retrieving user by ID: " + userId, e);
            throw new ValidationException("Failed to retrieve user: " + e.getMessage());
        }
    }

    @Override
    @RolesAllowed("ADMIN")
    public boolean updateUserStatus(String userId, UserStatus newStatus, String reason) {
        try {
            LOGGER.info("Updating status for user " + userId + " to " + newStatus);
            
            User user = entityManager.find(User.class, Long.parseLong(userId));
            if (user == null) {
                LOGGER.warning("User not found with ID: " + userId);
                return false;
            }

            UserStatus oldStatus = user.getStatus();
            
            user.setStatus(newStatus);
            
            if (newStatus == UserStatus.ACTIVE) {
                TypedQuery<Account> accountQuery = entityManager.createQuery(
                    "SELECT a FROM Account a WHERE a.user.id = :userId", Account.class);
                accountQuery.setParameter("userId", Long.parseLong(userId));
                List<Account> accounts = accountQuery.getResultList();
                
                for (Account account : accounts) {
                    if (account.getStatus() == AccountStatus.PENDING) {
                        account.setStatus(AccountStatus.ACTIVE);
                    }
                }
            }
            
            if (newStatus == UserStatus.DEACTIVATED) {
                TypedQuery<Account> accountQuery = entityManager.createQuery(
                    "SELECT a FROM Account a WHERE a.user.id = :userId", Account.class);
                accountQuery.setParameter("userId", Long.parseLong(userId));
                List<Account> accounts = accountQuery.getResultList();
                
                for (Account account : accounts) {
                    if (account.getStatus() != AccountStatus.CLOSED) {
                        account.setStatus(AccountStatus.INACTIVE);
                    }
                }
            }
            
            entityManager.merge(user);
            
            LOGGER.info(String.format("User %s status changed from %s to %s. Reason: %s",
                userId, oldStatus, newStatus, reason != null ? reason : "No reason provided"));
            
            return true;
            
        } catch (NumberFormatException e) {
            LOGGER.log(Level.SEVERE, "Invalid user ID format: " + userId, e);
            return false;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error updating user status", e);
            return false;
        }
    }

    private void validateRegistrationRequest(RegistrationRequest request) throws RegistrationException {
        if (request.getInitialDeposit() == null || request.getInitialDeposit().compareTo(java.math.BigDecimal.valueOf(1000)) < 0) {
            throw new RegistrationException("Minimum initial deposit is LKR 1,000");
        }

        if (request.getFirstName() == null || request.getFirstName().trim().isEmpty()) {
            throw new RegistrationException("First name is required");
        }

        if (request.getLastName() == null || request.getLastName().trim().isEmpty()) {
            throw new RegistrationException("Last name is required");
        }

        if (request.getEmail() == null || request.getEmail().trim().isEmpty()) {
            throw new RegistrationException("Email is required");
        }

        if (request.getUsername() == null || request.getUsername().trim().isEmpty()) {
            throw new RegistrationException("Username is required");
        }

        if (request.getPassword() == null || request.getPassword().length() < 8) {
            throw new RegistrationException("Password must be at least 8 characters");
        }

        if (!PasswordUtil.isPasswordValid(request.getPassword())) {
            throw new RegistrationException("Password must contain at least one uppercase letter, one lowercase letter, one digit, and one special character");
        }

        if (request.getNationalId() == null || request.getNationalId().trim().isEmpty()) {
            throw new RegistrationException("National ID is required");
        }

        if (request.getBranchId() == null) {
            throw new RegistrationException("Branch selection is required");
        }

        if (!request.isTermsAccepted()) {
            throw new RegistrationException("You must accept the terms and conditions");
        }
    }

    private User createUserFromRequest(RegistrationRequest request) {
        User user = new User();
        user.setFirstName(request.getFirstName());
        user.setLastName(request.getLastName());
        user.setEmail(request.getEmail());
        user.setUsername(request.getUsername());

        user.setPassword(request.getPassword());

        user.setPhone(request.getPhone());
        user.setDateOfBirth(request.getDateOfBirth());
        user.setNationalId(request.getNationalId());
        user.setAddressLine1(request.getAddressLine1());
        user.setAddressLine2(request.getAddressLine2());
        user.setZipCode(request.getZipCode());
        user.setOccupation(request.getOccupation());
        user.setUserRole(UserRole.USER);
        user.setStatus(UserStatus.PENDING);
        user.setSecurityQuestion(request.getSecurityQuestion());

        user.setSecurityAnswer(request.getSecurityAnswer());

        user.setTermsAccepted(request.isTermsAccepted());
        user.setMarketingOptIn(request.isMarketingOptIn());

        return user;
    }

    private Account createAccountForUser(User user, RegistrationRequest request, Branch branch) {
        String accountNumber = generateUniqueAccountNumber();

        Account account = new Account();
        account.setAccountNumber(accountNumber);
        account.setAccountType(request.getAccountType());
        account.setBalance(request.getInitialDeposit());
        account.setInitialDeposit(request.getInitialDeposit());
        account.setMonthlyIncome(request.getMonthlyIncome());
        account.setStatus(AccountStatus.PENDING);
        account.setUser(user);
        account.setBranch(branch);

        return account;
    }

    private String generateUniqueAccountNumber() {
        String accountNumber;
        boolean exists;

        do {
            accountNumber = PasswordUtil.generateAccountNumber();
            TypedQuery<Long> query = entityManager.createQuery(
                    "SELECT COUNT(a) FROM Account a WHERE a.accountNumber = :accountNumber", Long.class);
            query.setParameter("accountNumber", accountNumber);
            exists = query.getSingleResult() > 0;
        } while (exists);

        return accountNumber;
    }

    private Branch getBranchById(Long branchId) {
        try {
            return entityManager.find(Branch.class, branchId);
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Error finding branch with ID: " + branchId, e);
            return null;
        }
    }
}
