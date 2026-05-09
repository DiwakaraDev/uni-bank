package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonDeserializationContext;
import com.google.gson.JsonDeserializer;
import com.google.gson.JsonElement;
import com.google.gson.JsonParseException;
import com.google.gson.JsonSyntaxException;
import lk.jiat.unibank.core.dto.RegistrationRequest;
import lk.jiat.unibank.core.dto.RegistrationResponse;
import lk.jiat.unibank.core.enums.AccountType;
import lk.jiat.unibank.core.enums.IncomeRange;
import lk.jiat.unibank.core.exception.RegistrationException;
import lk.jiat.unibank.core.service.UserService;

import jakarta.annotation.security.PermitAll;
import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.math.BigDecimal;
import java.lang.reflect.Type;
import java.time.LocalDate;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name = "UserRegistrationServlet", urlPatterns = {"/UserRegistrationServlet"})
@PermitAll
public class UserRegistrationServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(UserRegistrationServlet.class.getName());

    @EJB
    private UserService userService;

    private Gson gson = new GsonBuilder()
            .registerTypeAdapter(LocalDate.class, new JsonDeserializer<LocalDate>() {
                @Override
                public LocalDate deserialize(JsonElement json, Type type, JsonDeserializationContext context)
                        throws JsonParseException {
                    return LocalDate.parse(json.getAsString());
                }
            })
            .create();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        setCorsHeaders(response);

        RegistrationResponse registrationResponse;

        try {
            LOGGER.info("Processing registration request...");

            RegistrationRequest registrationRequest = parseJsonRequest(request);

            if (registrationRequest == null) {
                LOGGER.warning("Invalid request format received");
                registrationResponse = new RegistrationResponse(false, "Invalid request format");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(registrationResponse));
                return;
            }

            LOGGER.info("Processing registration request for: " + registrationRequest.getEmail());

            registrationResponse = userService.registerUser(registrationRequest);

            registrationResponse.setRedirectUrl("login.jsp?registered=true");

            LOGGER.info("Registration successful for: " + registrationRequest.getEmail());

        } catch (RegistrationException e) {
            LOGGER.log(Level.WARNING, "Registration failed", e);
            registrationResponse = new RegistrationResponse(false, e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);

        } catch (JsonSyntaxException e) {
            LOGGER.log(Level.WARNING, "Invalid JSON format", e);
            registrationResponse = new RegistrationResponse(false, "Invalid request format");
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected error during registration", e);
            registrationResponse = new RegistrationResponse(false, "An unexpected error occurred");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }

        response.getWriter().write(gson.toJson(registrationResponse));
    }

    @Override
    protected void doOptions(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setCorsHeaders(response);
        response.setStatus(HttpServletResponse.SC_OK);
    }

    private RegistrationRequest parseJsonRequest(HttpServletRequest request) throws IOException {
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
            RegistrationRequest registrationRequest = gson.fromJson(jsonString, RegistrationRequest.class);

            if (registrationRequest != null) {
                // Convert account type string to enum
                if (registrationRequest.getAccountType() == null) {
                    String accountTypeStr = extractJsonValue(jsonString, "accountType");
                    if (accountTypeStr != null) {
                        try {
                            registrationRequest.setAccountType(AccountType.valueOf(accountTypeStr.toUpperCase()));
                        } catch (IllegalArgumentException e) {
                            LOGGER.warning("Invalid account type: " + accountTypeStr);
                        }
                    }
                }

                if (registrationRequest.getMonthlyIncome() == null) {
                    String incomeStr = extractJsonValue(jsonString, "monthlyIncome");
                    if (incomeStr != null) {
                        registrationRequest.setMonthlyIncome(convertToIncomeRange(incomeStr));
                    }
                }

                if (registrationRequest.getInitialDeposit() == null) {
                    String depositStr = extractJsonValue(jsonString, "initialDeposit");
                    if (depositStr != null) {
                        try {
                            registrationRequest.setInitialDeposit(new BigDecimal(depositStr));
                        } catch (NumberFormatException e) {
                            LOGGER.warning("Invalid initial deposit: " + depositStr);
                        }
                    }
                }

                if (registrationRequest.getBranchId() == null) {
                    String branchIdStr = extractJsonValue(jsonString, "branchId");
                    if (branchIdStr != null) {
                        try {
                            registrationRequest.setBranchId(Long.parseLong(branchIdStr));
                        } catch (NumberFormatException e) {
                            LOGGER.warning("Invalid branch ID: " + branchIdStr);
                        }
                    }
                }

                if (registrationRequest.getDateOfBirth() == null) {
                    String dobStr = extractJsonValue(jsonString, "dateOfBirth");
                    if (dobStr != null) {
                        try {
                            registrationRequest.setDateOfBirth(LocalDate.parse(dobStr));
                        } catch (Exception e) {
                            LOGGER.warning("Invalid date of birth: " + dobStr);
                        }
                    }
                }
            }

            return registrationRequest;

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error parsing JSON request", e);
            return null;
        }
    }

    private String extractJsonValue(String json, String key) {
        try {
            String searchKey = "\"" + key + "\"";
            int startIndex = json.indexOf(searchKey);
            if (startIndex == -1) return null;

            startIndex = json.indexOf(":", startIndex) + 1;
            int endIndex = json.indexOf(",", startIndex);
            if (endIndex == -1) {
                endIndex = json.indexOf("}", startIndex);
            }

            String value = json.substring(startIndex, endIndex).trim();
            return value.replace("\"", "").replace("\\", "");
        } catch (Exception e) {
            return null;
        }
    }

    private IncomeRange convertToIncomeRange(String incomeStr) {
        if (incomeStr == null) return IncomeRange.UNDER_25000;

        switch (incomeStr.toLowerCase().replace("-", "_")) {
            case "under_25000":
                return IncomeRange.UNDER_25000;
            case "25000_50000":
                return IncomeRange.RANGE_25000_50000;
            case "50000_100000":
                return IncomeRange.RANGE_50000_100000;
            case "100000_200000":
                return IncomeRange.RANGE_100000_200000;
            case "200000_500000":
                return IncomeRange.RANGE_200000_500000;
            case "over_500000":
                return IncomeRange.OVER_500000;
            default:
                return IncomeRange.UNDER_25000;
        }
    }

    private void setCorsHeaders(HttpServletResponse response) {
        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
        response.setHeader("Access-Control-Max-Age", "3600");
    }
}
