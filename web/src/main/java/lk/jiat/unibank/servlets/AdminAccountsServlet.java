package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import jakarta.annotation.Resource;
import jakarta.ejb.EJB;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.transaction.UserTransaction;
import lk.jiat.unibank.core.enums.AccountStatus;
import lk.jiat.unibank.core.enums.UserRole;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.dto.ApiResponse;
import lk.jiat.unibank.core.service.UserService;

import java.io.IOException;
import java.io.BufferedReader;
import java.util.List;
import java.util.Map;
import java.util.HashMap;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.time.LocalDateTime;

@WebServlet("/api/admin/accounts/*")
public class AdminAccountsServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(AdminAccountsServlet.class.getName());
    private final Gson gson;
    
    private static final Map<String, AccountStatus> STATUS_MAP = new HashMap<>();
    static {
        STATUS_MAP.put("All Status", null);
        STATUS_MAP.put("Pending", AccountStatus.PENDING);
        STATUS_MAP.put("Active", AccountStatus.ACTIVE);
        STATUS_MAP.put("Inactive", AccountStatus.INACTIVE);
        STATUS_MAP.put("Suspended", AccountStatus.SUSPENDED);
        STATUS_MAP.put("Closed", AccountStatus.CLOSED);
        STATUS_MAP.put("Blocked", AccountStatus.BLOCKED);
    }
    
    @PersistenceContext
    private EntityManager entityManager;
    
    @Resource
    private UserTransaction userTransaction;
    
    @EJB
    private UserService userService;
    
    public AdminAccountsServlet() {
        this.gson = new GsonBuilder()
                .registerTypeAdapter(LocalDateTime.class, new LocalDateTimeAdapter())
                .registerTypeAdapter(Account.class, new AccountTypeAdapter())
                .create();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        
        try {
            String pathInfo = request.getPathInfo();
            if (pathInfo != null && !pathInfo.equals("/")) {
                String accountId = pathInfo.substring(1); // Remove leading slash
                try {
                    Long id = Long.parseLong(accountId);
                    Account account = entityManager.find(Account.class, id);
                    
                    if (account != null && account.getUser().getUserRole() != UserRole.ADMIN) {
                        ApiResponse apiResponse = new ApiResponse(true, "Account retrieved successfully", account);
                        response.getWriter().write(gson.toJson(apiResponse));
                    } else {
                        ApiResponse apiResponse = new ApiResponse(false, "Account not found");
                        response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                        response.getWriter().write(gson.toJson(apiResponse));
                    }
                    return;
                } catch (NumberFormatException e) {
                    ApiResponse apiResponse = new ApiResponse(false, "Invalid account ID format");
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write(gson.toJson(apiResponse));
                    return;
                }
            }
            
            String searchTerm = request.getParameter("search");
            String statusParam = request.getParameter("status");
            
            AccountStatus status = STATUS_MAP.get(statusParam);
            if (statusParam != null && !statusParam.equals("All Status") && status == null) {
                ApiResponse apiResponse = new ApiResponse(false, "Invalid status value: " + statusParam);
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(apiResponse));
                return;
            }
            
            StringBuilder queryBuilder = new StringBuilder("SELECT a FROM Account a WHERE a.user.userRole != :adminRole");
            if (status != null || (searchTerm != null && !searchTerm.trim().isEmpty())) {
                if (status != null) {
                    queryBuilder.append(" AND a.status = :status");
                }
                if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                    queryBuilder.append(" AND (a.accountNumber LIKE :searchTerm OR a.user.firstName LIKE :searchTerm OR a.user.lastName LIKE :searchTerm)");
                }
            }
            queryBuilder.append(" ORDER BY a.createdAt DESC");
            
            TypedQuery<Account> query = entityManager.createQuery(queryBuilder.toString(), Account.class);
            query.setParameter("adminRole", UserRole.ADMIN);
            if (status != null) {
                query.setParameter("status", status);
            }
            if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                query.setParameter("searchTerm", "%" + searchTerm.trim() + "%");
            }
            
            List<Account> accounts = query.getResultList();
            
            if (accounts == null || accounts.isEmpty()) {
                String message = status != null 
                    ? "No accounts found with status: " + status.getDescription()
                    : "No accounts found";
                if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                    message += " matching search term: " + searchTerm;
                }
                ApiResponse apiResponse = new ApiResponse(true, message, accounts);
                response.getWriter().write(gson.toJson(apiResponse));
            } else {
                ApiResponse apiResponse = new ApiResponse(true, "Accounts retrieved successfully", accounts);
                response.getWriter().write(gson.toJson(apiResponse));
            }
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error retrieving accounts", e);
            
            ApiResponse apiResponse = new ApiResponse(false, "Failed to retrieve accounts: " + e.getMessage());
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write(gson.toJson(apiResponse));
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        
        try {
            StringBuilder buffer = new StringBuilder();
            BufferedReader reader = request.getReader();
            String line;
            while ((line = reader.readLine()) != null) {
                buffer.append(line);
            }
            
            Map<String, String> requestData = gson.fromJson(buffer.toString(), Map.class);
            String accountId = requestData.get("accountId");
            String newStatus = requestData.get("status");
            String reason = requestData.get("reason"); // Optional reason for status change
            
            if (accountId == null || newStatus == null) {
                ApiResponse apiResponse = new ApiResponse(false, "Account ID and new status are required");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(apiResponse));
                return;
            }
            
            AccountStatus status;
            try {
                status = AccountStatus.valueOf(newStatus.toUpperCase());
            } catch (IllegalArgumentException e) {
                ApiResponse apiResponse = new ApiResponse(false, "Invalid status value: " + newStatus);
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(apiResponse));
                return;
            }
            
            userTransaction.begin();
            
            try {
                Account account = entityManager.find(Account.class, Long.parseLong(accountId));
                if (account == null) {
                    userTransaction.rollback();
                    ApiResponse apiResponse = new ApiResponse(false, "Account not found");
                    response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    response.getWriter().write(gson.toJson(apiResponse));
                    return;
                }
                
                if (account.getUser().getUserRole() == UserRole.ADMIN) {
                    userTransaction.rollback();
                    ApiResponse apiResponse = new ApiResponse(false, "Cannot modify admin account status");
                    response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    response.getWriter().write(gson.toJson(apiResponse));
                    return;
                }
                
                account.setStatus(status);
                entityManager.merge(account);
                
                userTransaction.commit();
                
                ApiResponse apiResponse = new ApiResponse(true, 
                    "Account status updated to " + status.getDescription());
                response.getWriter().write(gson.toJson(apiResponse));
                
            } catch (Exception e) {
                try {
                    userTransaction.rollback();
                } catch (Exception rollbackError) {
                    LOGGER.log(Level.SEVERE, "Error during transaction rollback", rollbackError);
                }
                throw e;
            }
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error updating account status", e);
            ApiResponse apiResponse = new ApiResponse(false, 
                "Failed to update account status: " + e.getMessage());
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write(gson.toJson(apiResponse));
        }
    }
}

