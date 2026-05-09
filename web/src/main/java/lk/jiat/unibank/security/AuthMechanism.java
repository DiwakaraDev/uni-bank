package lk.jiat.unibank.security;

import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Inject;
import jakarta.security.enterprise.AuthenticationException;
import jakarta.security.enterprise.AuthenticationStatus;
import jakarta.security.enterprise.authentication.mechanism.http.AuthenticationParameters;
import jakarta.security.enterprise.authentication.mechanism.http.AutoApplySession;
import jakarta.security.enterprise.authentication.mechanism.http.HttpAuthenticationMechanism;
import jakarta.security.enterprise.authentication.mechanism.http.HttpMessageContext;
import jakarta.security.enterprise.credential.UsernamePasswordCredential;
import jakarta.security.enterprise.identitystore.CredentialValidationResult;
import jakarta.security.enterprise.identitystore.IdentityStore;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.HashSet;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;

@AutoApplySession
@ApplicationScoped
public class AuthMechanism implements HttpAuthenticationMechanism {

    private static final Logger LOGGER = Logger.getLogger(AuthMechanism.class.getName());

    @Inject
    @AppIdentityStoreQualifier
    IdentityStore identityStore;

    @Override
    public AuthenticationStatus validateRequest(HttpServletRequest request,
                                             HttpServletResponse response,
                                             HttpMessageContext context) throws AuthenticationException {

        LOGGER.info("Validating request for: " + request.getRequestURI());

        if (context.getCallerPrincipal() != null) {
            LOGGER.info("User already authenticated in security context");
            return context.doNothing();
        }

        HttpSession session = request.getSession(false);
        if (session != null && Boolean.TRUE.equals(session.getAttribute("isLoggedIn"))) {
            LOGGER.info("Valid session found, proceeding with authentication");
            return handleExistingSession(session, context);
        }

        if (isLoginRequest(request)) {
            LOGGER.info("Processing login request");
            return handleLoginRequest(request, response, context);
        }

        if (context.isProtected()) {
            LOGGER.info("Protected resource accessed without authentication");
            return handleUnauthenticatedAccess(request, response, context);
        }

        return context.doNothing();
    }

    private boolean isLoginRequest(HttpServletRequest request) {
        String uri = request.getRequestURI();
        return (uri.endsWith("UserLoginServlet") || uri.endsWith("AdminLoginServlet"))
               && "POST".equalsIgnoreCase(request.getMethod());
    }

    private AuthenticationStatus handleExistingSession(HttpSession session, HttpMessageContext context) {
        String username = (String) session.getAttribute("username");
        if (username != null) {
            LOGGER.info("Restoring security context for user/admin: " + username);
            Set<String> roles = new HashSet<>();
            
            String role = (String) session.getAttribute("userRole");
            if (role != null) {
                roles.add(role);
                LOGGER.info("Adding role from session: " + role);
            }

            if (Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
                roles.add("ADMIN");
                LOGGER.info("Adding ADMIN role based on isAdmin flag");
            }

            if (!roles.isEmpty()) {
                LOGGER.info("Restoring security context with roles: " + roles);
                return context.notifyContainerAboutLogin(username, roles);
            }
        }
        return context.doNothing();
    }

    private AuthenticationStatus handleLoginRequest(HttpServletRequest request,
                                                  HttpServletResponse response,
                                                  HttpMessageContext context) throws AuthenticationException {
        try {
            AuthenticationParameters authParameters = context.getAuthParameters();
            if (authParameters != null && authParameters.getCredential() != null) {
                LOGGER.info("Validating credentials");
                CredentialValidationResult result = identityStore.validate(authParameters.getCredential());

                if (result.getStatus() == CredentialValidationResult.Status.VALID) {
                    LOGGER.info("Credentials validated successfully for: " + result.getCallerPrincipal().getName());
                    LOGGER.info("Assigned roles: " + result.getCallerGroups());

                    HttpSession session = request.getSession(false);
                    if (session != null) {
                        session.setAttribute("userRole", result.getCallerGroups().iterator().next());
                        session.setAttribute("isAdmin", result.getCallerGroups().contains("ADMIN"));
                        LOGGER.info("Updated session with validated roles");
                    }

                    return context.notifyContainerAboutLogin(result);
                } else {
                    LOGGER.warning("Invalid credentials - Status: " + result.getStatus());
                    return AuthenticationStatus.SEND_FAILURE;
                }
            }
            LOGGER.info("No authentication parameters found");
            return context.doNothing();
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error during login request handling", e);
            return AuthenticationStatus.SEND_FAILURE;
        }
    }

    private AuthenticationStatus handleUnauthenticatedAccess(HttpServletRequest request,
                                                           HttpServletResponse response,
                                                           HttpMessageContext context) {
        String requestURI = request.getRequestURI();

        if (requestURI.contains("/admin/")) {
            LOGGER.warning("Unauthorized attempt to access admin resource: " + requestURI);
            try {
                response.sendRedirect(request.getContextPath() + "/admin/admin-login.jsp");
            } catch (Exception e) {
                LOGGER.severe("Error redirecting to admin login: " + e.getMessage());
            }
            return AuthenticationStatus.SEND_FAILURE;
        }

        try {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        } catch (Exception e) {
            LOGGER.severe("Error redirecting to login: " + e.getMessage());
        }
        return AuthenticationStatus.SEND_FAILURE;
    }
}
