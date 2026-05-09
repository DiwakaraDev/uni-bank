package lk.jiat.unibank.ejb.bean;

import lk.jiat.unibank.core.dto.LoginRequest;
import lk.jiat.unibank.core.dto.LoginResponse;
import lk.jiat.unibank.core.enums.AccountStatus;
import lk.jiat.unibank.core.enums.UserRole;
import lk.jiat.unibank.core.enums.UserStatus;
import lk.jiat.unibank.core.exception.LoginException;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.model.User;
import lk.jiat.unibank.core.service.LoginService;
import lk.jiat.unibank.core.service.UserService;

import jakarta.annotation.security.PermitAll;
import jakarta.ejb.EJB;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.NoResultException;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

@Stateless
public class LoginServiceBean implements LoginService {

    private static final Logger LOGGER = Logger.getLogger(LoginServiceBean.class.getName());

    @PersistenceContext
    private EntityManager entityManager;

    @EJB
    private UserService userService;

    @Override
    @PermitAll
    public LoginResponse authenticateUser(LoginRequest request) throws LoginException {
        try {
            LOGGER.info("Starting authentication for user: " + request.getUsername());

            validateLoginRequest(request);

            User user = null;
            try {
                if (request.getUsername().contains("@")) {
                    user = authenticateByEmail(request.getUsername(), request.getPassword());
                } else {
                    user = authenticateByUsername(request.getUsername(), request.getPassword());
                }
            } catch (LoginException e) {
                LOGGER.warning("Authentication failed for user: " + request.getUsername() + " - " + e.getMessage());
                throw e;
            }

            if (!validateUserStatus(user)) {
                throw new LoginException("Account access is not enabled", "ACCOUNT_ACCESS_DISABLED");
            }

            if (user.getUserRole() == UserRole.USER && !validateAccountStatus(user)) {
                throw new LoginException("No active accounts found", "ACCOUNT_ACCESS_DISABLED");
            }

            Integer accountId = null;
            if (user.getUserRole() == UserRole.USER) {
                accountId = getPrimaryAccountId(user);
            }

            LoginResponse response = new LoginResponse(
                    true,
                    "Login successful",
                    user.getId().toString(),
                    user.getUsername(),
                    user.getEmail(),
                    user.getFirstName(),
                    user.getLastName(),
                    user.getUserRole().name()
            );

            response.setUserStatus(user.getStatus().name());
            if (accountId != null) {
                response.setAccountId(accountId.toString());
            }
            response.setRedirectUrl(determineRedirectUrl(user));

            user.setLastLogin(LocalDateTime.now());
            entityManager.merge(user);

            LOGGER.info("Authentication successful for user: " + user.getEmail());
            return response;

        } catch (LoginException e) {
            throw e;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Authentication failed", e);
            throw new LoginException("Authentication failed: " + e.getMessage(), e);
        }
    }

    @Override
    @PermitAll
    public User authenticateByEmail(String email, String password) throws LoginException {
        try {
            LOGGER.info("Attempting to authenticate user by email: " + email);

            TypedQuery<User> query = entityManager.createNamedQuery("User.findByEmail", User.class);
            query.setParameter("email", email);
            User user = query.getSingleResult();

            LOGGER.info("User found by email: " + user.getUsername() + ", checking password...");

            if (!user.validatePassword(password)) {
                LOGGER.warning("Password validation failed for user: " + email);
                throw new LoginException("Invalid credentials", "INVALID_CREDENTIALS");
            }

            LOGGER.info("Password validation successful for user: " + email);
            return user;

        } catch (NoResultException e) {
            LOGGER.warning("User not found with email: " + email);
            throw new LoginException("Invalid credentials", "INVALID_CREDENTIALS");
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Error authenticating user by email: " + email, e);
            throw new LoginException("Authentication failed", "AUTH_ERROR");
        }
    }

    @Override
    @PermitAll
    public User authenticateByUsername(String username, String password) throws LoginException {
        try {
            LOGGER.info("Attempting to authenticate user by username: " + username);

            TypedQuery<User> query = entityManager.createNamedQuery("User.findByUsername", User.class);
            query.setParameter("username", username);
            User user = query.getSingleResult();

            LOGGER.info("User found by username: " + user.getUsername() + ", checking password...");

            if (!user.validatePassword(password)) {
                LOGGER.warning("Password validation failed for user: " + username);
                throw new LoginException("Invalid credentials", "INVALID_CREDENTIALS");
            }

            LOGGER.info("Password validation successful for user: " + username);
            return user;

        } catch (NoResultException e) {
            LOGGER.warning("User not found with username: " + username);
            throw new LoginException("Invalid credentials", "INVALID_CREDENTIALS");
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Error authenticating user by username: " + username, e);
            throw new LoginException("Authentication failed", "AUTH_ERROR");
        }
    }

    @Override
    @PermitAll
    public boolean validateUserAndAccountStatus(User user) throws LoginException {

        if (user.getUserRole() == UserRole.ADMIN) {
            return validateUserStatus(user);
        }

        return validateUserStatus(user) && validateAccountStatus(user);
    }

    @Override
    @PermitAll
    public boolean validateUserStatus(User user) throws LoginException {
        if (user == null) {
            return false;
        }

        UserStatus status = user.getStatus();
        boolean isValid = status == UserStatus.ACTIVE;

        LOGGER.info("User " + user.getUsername() + " status validation: " + status + " - " + (isValid ? "Valid" : "Invalid"));

        return isValid;
    }

    @Override
    @PermitAll
    public boolean validateAccountStatus(User user) throws LoginException {
        if (user == null) {
            return false;
        }

        try {
            TypedQuery<Long> query = entityManager.createQuery(
                    "SELECT COUNT(a) FROM Account a WHERE a.user.id = :userId AND a.status = :status",
                    Long.class);
            query.setParameter("userId", user.getId());
            query.setParameter("status", AccountStatus.ACTIVE);
            
            long activeAccounts = query.getSingleResult();
            
            LOGGER.info("User " + user.getUsername() + " has " + activeAccounts + " active accounts");
            
            return activeAccounts > 0;
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Error checking account status for user: " + user.getId(), e);
            throw new LoginException("Error validating account status", "VALIDATION_ERROR");
        }
    }

    @Override
    @PermitAll
    public String determineRedirectUrl(User user) {
        if (user == null) {
            return "login.jsp";
        }

        return user.getUserRole() == UserRole.ADMIN ? 
               "admin/admin-dashboard.jsp" : 
               "dashboard.jsp";
    }

    @PermitAll
    public Integer getPrimaryAccountId(User user) throws LoginException {
        try {
            TypedQuery<Account> query = entityManager.createNamedQuery("Account.findByUserId", Account.class);
            query.setParameter("userId", user.getId());
            List<Account> accounts = query.getResultList();

            return accounts.stream()
                    .filter(account -> account.getStatus() == AccountStatus.ACTIVE)
                    .findFirst()
                    .map(account -> account.getId().intValue())
                    .orElse(null);
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Error retrieving account ID for user: " + user.getId(), e);
            return null;
        }
    }

    private void validateLoginRequest(LoginRequest request) throws LoginException {
        Map<String, String> errors = new HashMap<>();

        if (request.getUsername() == null || request.getUsername().trim().isEmpty()) {
            errors.put("username", "Username or email is required");
        }

        if (request.getPassword() == null || request.getPassword().trim().isEmpty()) {
            errors.put("password", "Password is required");
        }

        if (request.getUsername() != null && request.getUsername().trim().length() < 3) {
            errors.put("username", "Username must be at least 3 characters");
        }

        if (request.getPassword() != null && request.getPassword().length() < 8) {
            errors.put("password", "Password must be at least 8 characters");
        }

        if (!errors.isEmpty()) {
            LoginException ex = new LoginException("Validation failed", "VALIDATION_ERROR");
            throw ex;
        }
    }
}
