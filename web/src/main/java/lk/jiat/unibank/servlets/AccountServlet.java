package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import jakarta.ejb.EJB;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.jiat.unibank.core.enums.AccountStatus;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.service.UserService;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDateTime;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.stream.Collectors;

@WebServlet("/api/accounts/*")
public class AccountServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(AccountServlet.class.getName());

    @PersistenceContext
    private EntityManager entityManager;

    @EJB
    private UserService userService;

    private final Gson gson = new GsonBuilder()
            .registerTypeAdapter(LocalDateTime.class, new LocalDateTimeAdapter())
            .create();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();
        
        if ("/user".equals(pathInfo)) {
            handleUserAccounts(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void handleUserAccounts(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("isLoggedIn") == null ||
                !(Boolean) session.getAttribute("isLoggedIn")) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "User not logged in");
            return;
        }

        String userIdStr = (String) session.getAttribute("userId");
        if (userIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "User ID not found in session");
            return;
        }

        try {
            Long userId = Long.parseLong(userIdStr);

            TypedQuery<Account> query = entityManager.createNamedQuery("Account.findByUserId", Account.class);
            query.setParameter("userId", userId);
            List<Account> accounts = query.getResultList();

            List<AccountDTO> accountDTOs = accounts.stream()
                    .filter(account -> account.getStatus() == AccountStatus.ACTIVE)
                    .map(account -> new AccountDTO(
                            account.getId().intValue(),
                            account.getAccountNumber(),
                            account.getAccountType().name(),
                            account.getBalance()
                    ))
                    .collect(Collectors.toList());

            PrintWriter out = response.getWriter();
            out.print(gson.toJson(accountDTOs));
            out.flush();

        } catch (NumberFormatException e) {
            LOGGER.log(Level.WARNING, "Invalid user ID format", e);
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid user ID format");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error fetching user accounts", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error fetching accounts");
        }
    }

    private static class AccountDTO {
        private final int id;
        private final String accountNumber;
        private final String accountType;
        private final java.math.BigDecimal balance;

        public AccountDTO(int id, String accountNumber, String accountType, java.math.BigDecimal balance) {
            this.id = id;
            this.accountNumber = accountNumber;
            this.accountType = accountType;
            this.balance = balance;
        }

        public int getId() { return id; }
        public String getAccountNumber() { return accountNumber; }
        public String getAccountType() { return accountType; }
        public java.math.BigDecimal getBalance() { return balance; }
    }
} 