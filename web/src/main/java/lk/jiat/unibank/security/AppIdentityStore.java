package lk.jiat.unibank.security;

import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Inject;
import jakarta.security.enterprise.credential.Credential;
import jakarta.security.enterprise.credential.UsernamePasswordCredential;
import jakarta.security.enterprise.identitystore.CredentialValidationResult;
import jakarta.security.enterprise.identitystore.IdentityStore;
import jakarta.ejb.EJB;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.jiat.unibank.core.enums.UserRole;
import lk.jiat.unibank.core.enums.UserStatus;
import lk.jiat.unibank.core.exception.LoginException;
import lk.jiat.unibank.core.model.User;
import lk.jiat.unibank.core.service.LoginService;

import java.util.HashSet;
import java.util.Set;
import java.util.logging.Logger;

@ApplicationScoped
@AppIdentityStoreQualifier
public class AppIdentityStore implements IdentityStore {

    private static final Logger LOGGER = Logger.getLogger(AppIdentityStore.class.getName());

    @EJB
    private LoginService loginService;

    @PersistenceContext
    private EntityManager entityManager;

    @Override
    public CredentialValidationResult validate(Credential credential) {
        if (credential instanceof UsernamePasswordCredential) {
            UsernamePasswordCredential upc = (UsernamePasswordCredential) credential;

            try {
                LOGGER.info("Validating credentials for user: " + upc.getCaller());

                User user = null;
                try {
                    if (upc.getCaller().contains("@")) {
                        user = loginService.authenticateByEmail(upc.getCaller(), upc.getPasswordAsString());
                    } else {
                        user = loginService.authenticateByUsername(upc.getCaller(), upc.getPasswordAsString());
                    }

                    if (user.getStatus() != UserStatus.ACTIVE) {
                        LOGGER.warning("User " + user.getEmail() + " is not active. Status: " + user.getStatus());
                        return CredentialValidationResult.INVALID_RESULT;
                    }

                    Set<String> roles = new HashSet<>();
                    roles.add(user.getUserRole().name());
                    
                    LOGGER.info("Authentication successful for: " + user.getEmail() +
                            " with role: " + user.getUserRole().name());

                    return new CredentialValidationResult(
                            user.getEmail(),
                            roles
                    );
                } catch (LoginException e) {
                    LOGGER.warning("Authentication failed: " + e.getMessage());
                    return CredentialValidationResult.INVALID_RESULT;
                }
            } catch (Exception e) {
                LOGGER.severe("Error during authentication: " + e.getMessage());
                return CredentialValidationResult.NOT_VALIDATED_RESULT;
            }
        }

        return CredentialValidationResult.NOT_VALIDATED_RESULT;
    }
}
