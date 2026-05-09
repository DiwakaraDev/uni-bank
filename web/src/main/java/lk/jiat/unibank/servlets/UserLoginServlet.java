package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonSyntaxException;
import lk.jiat.unibank.core.dto.LoginRequest;
import lk.jiat.unibank.core.dto.LoginResponse;
import lk.jiat.unibank.core.exception.LoginException;
import lk.jiat.unibank.core.service.LoginService;

import jakarta.annotation.security.PermitAll;
import jakarta.ejb.EJB;
import jakarta.inject.Inject;
import jakarta.security.enterprise.AuthenticationStatus;
import jakarta.security.enterprise.SecurityContext;
import jakarta.security.enterprise.authentication.mechanism.http.AuthenticationParameters;
import jakarta.security.enterprise.credential.UsernamePasswordCredential;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name = "UserLoginServlet", urlPatterns = {"/UserLoginServlet"})
@PermitAll
public class UserLoginServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(UserLoginServlet.class.getName());

    @EJB
    private LoginService loginService;

    @Inject
    private SecurityContext securityContext;

    private Gson gson = new GsonBuilder()
            .registerTypeAdapter(LocalDateTime.class, new LocalDateTimeAdapter())
            .create();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setHeader("Expires", "0");
        setCorsHeaders(response);

        LoginResponse loginResponse;

        try {
            LOGGER.info("Processing login request...");

            LoginRequest loginRequest = parseJsonRequest(request);

            if (loginRequest == null) {
                LOGGER.warning("Invalid login request format received");
                loginResponse = new LoginResponse(false, "Invalid request format");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(loginResponse));
                return;
            }

            LOGGER.info("Processing login request for: " + loginRequest.getUsername());

            loginResponse = loginService.authenticateUser(loginRequest);

            if (loginResponse.isSuccess()) {
                HttpSession oldSession = request.getSession(false);
                if (oldSession != null) {
                    oldSession.invalidate();
                }

                HttpSession session = request.getSession(true);

                // Store session attributes with consistent types
                session.setAttribute("isLoggedIn", Boolean.TRUE);
                session.setAttribute("user", loginResponse);
                session.setAttribute("userRole", loginResponse.getUserRole().toString());
                session.setAttribute("userId", loginResponse.getUserId());
                session.setAttribute("username", loginResponse.getUsername());
                session.setAttribute("email", loginResponse.getEmail());
                session.setAttribute("userEmail", loginResponse.getEmail());
                session.setAttribute("userFullName", loginResponse.getFirstName() + " " + loginResponse.getLastName());
                session.setAttribute("loginTime", LocalDateTime.now().toString());

                if (loginResponse.getAccountId() != null) {
                    session.setAttribute("accountId", loginResponse.getAccountId().toString());
                }

                session.setMaxInactiveInterval(30 * 60);

                try {
                    AuthenticationStatus authStatus = securityContext.authenticate(
                            request,
                            response,
                            AuthenticationParameters.withParams()
                                    .credential(new UsernamePasswordCredential(
                                            loginRequest.getUsername(),
                                            loginRequest.getPassword()))
                    );

                    if (authStatus == AuthenticationStatus.SUCCESS) {
                        LOGGER.info("Security context authentication successful");
                        // Set the redirect URL with context path
                        String contextPath = request.getContextPath();
                        loginResponse.setRedirectUrl(contextPath + "/dashboard.jsp");
                    } else {
                        LOGGER.warning("Security context authentication failed - Status: " + authStatus);
                        session.invalidate();
                        loginResponse.setSuccess(false);
                        loginResponse.setMessage("Authentication failed");
                        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                    }
                } catch (Exception e) {
                    LOGGER.log(Level.SEVERE, "Security context authentication error", e);
                    session.invalidate();
                    loginResponse.setSuccess(false);
                    loginResponse.setMessage("Authentication failed");
                    response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                }

                if (loginResponse.isSuccess()) {
                    LOGGER.info("Login successful - Session attributes set:");
                    LOGGER.info("  - isLoggedIn: " + session.getAttribute("isLoggedIn"));
                    LOGGER.info("  - username: " + session.getAttribute("username"));
                    LOGGER.info("  - userEmail: " + session.getAttribute("userEmail"));
                    LOGGER.info("  - userId: " + session.getAttribute("userId"));
                    LOGGER.info("  - accountId: " + session.getAttribute("accountId"));
                }
            }

        } catch (LoginException e) {
            LOGGER.log(Level.WARNING, "Login failed", e);

            // Enhanced error handling for account access status
            String errorMessage = e.getMessage();
            if ("ACCOUNT_ACCESS_DISABLED".equals(e.getErrorCode())) {
                errorMessage = "Account access is not enabled. Please contact support.";
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            } else if ("INVALID_CREDENTIALS".equals(e.getErrorCode())) {
                errorMessage = "Invalid credentials";
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            } else if ("ACCOUNT_NOT_ACTIVE".equals(e.getErrorCode()) || "ACCOUNT_NOT_APPROVED".equals(e.getErrorCode())) {
                errorMessage = "Account is pending approval. Please contact support.";
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            } else {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            }

            loginResponse = new LoginResponse(false, errorMessage);
            loginResponse.setErrorCode(e.getErrorCode());

        } catch (JsonSyntaxException e) {
            LOGGER.log(Level.WARNING, "Invalid JSON format", e);
            loginResponse = new LoginResponse(false, "Invalid request format");
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected error during login", e);
            loginResponse = new LoginResponse(false, "An unexpected error occurred");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }

        response.getWriter().write(gson.toJson(loginResponse));
    }

    @Override
    protected void doOptions(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setCorsHeaders(response);
        response.setStatus(HttpServletResponse.SC_OK);
    }

    private LoginRequest parseJsonRequest(HttpServletRequest request) throws IOException {
        StringBuilder jsonBuilder = new StringBuilder();
        String line;

        try (BufferedReader reader = request.getReader()) {
            while ((line = reader.readLine()) != null) {
                jsonBuilder.append(line);
            }
        }

        String jsonString = jsonBuilder.toString();
        LOGGER.info("Received JSON: " + jsonString);

        if (jsonString.trim().isEmpty()) {
            LOGGER.warning("Empty JSON request received");
            return null;
        }

        try {
            return gson.fromJson(jsonString, LoginRequest.class);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error parsing JSON request", e);
            return null;
        }
    }

    private void setCorsHeaders(HttpServletResponse response) {
        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
        response.setHeader("Access-Control-Max-Age", "3600");
    }
}
