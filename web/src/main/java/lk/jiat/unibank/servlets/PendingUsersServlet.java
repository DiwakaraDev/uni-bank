package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.ExclusionStrategy;
import com.google.gson.FieldAttributes;
import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.jiat.unibank.core.dto.ApiResponse;
import lk.jiat.unibank.core.service.UserService;
import lk.jiat.unibank.core.model.User;
import lk.jiat.unibank.core.enums.UserStatus;
import jakarta.persistence.EntityManager;
import jakarta.persistence.Entity;
import java.io.BufferedReader;

import java.io.IOException;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.Map;
import java.util.HashMap;
import java.time.LocalDateTime;

@WebServlet("/api/admin/pending-users")
public class PendingUsersServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(PendingUsersServlet.class.getName());
    private final Gson gson;
    
    private static final Map<String, UserStatus> STATUS_MAP = new HashMap<>();
    static {
        STATUS_MAP.put("All Status", null);
        STATUS_MAP.put("Pending", UserStatus.PENDING);
        STATUS_MAP.put("Active", UserStatus.ACTIVE);
        STATUS_MAP.put("Suspended", UserStatus.SUSPENDED);
        STATUS_MAP.put("Deactivated", UserStatus.DEACTIVATED);
    }
    
    @EJB
    private UserService userService;
    
    public PendingUsersServlet() {
        this.gson = new GsonBuilder()
            .registerTypeAdapter(LocalDateTime.class, new LocalDateTimeAdapter())
            .setExclusionStrategies(new ExclusionStrategy() {
                @Override
                public boolean shouldSkipField(FieldAttributes f) {
                    String packageName = f.getDeclaringClass().getPackage() != null
                        ? f.getDeclaringClass().getPackage().getName() 
                        : "";
                    return packageName.startsWith("org.eclipse.persistence") ||
                           packageName.startsWith("jakarta.persistence");
                }

                @Override
                public boolean shouldSkipClass(Class<?> clazz) {
                    if (clazz == null) return false;
                    
                    String packageName = clazz.getPackage() != null
                        ? clazz.getPackage().getName() 
                        : "";
                        
                    return packageName.startsWith("org.eclipse.persistence") ||
                           packageName.startsWith("jakarta.persistence") ||
                           EntityManager.class.isAssignableFrom(clazz);
                }
            })
            .serializeNulls()
            .create();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        
        try {
            String searchTerm = request.getParameter("search");
            String statusParam = request.getParameter("status");
            
            UserStatus status = STATUS_MAP.get(statusParam);
            if (statusParam != null && !statusParam.equals("All Status") && status == null) {
                ApiResponse apiResponse = new ApiResponse(false, "Invalid status value: " + statusParam);
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(apiResponse));
                return;
            }
            
            List<User> users = userService.getUsersByStatus(status != null ? status.name() : null, searchTerm);
            
            if (users == null || users.isEmpty()) {
                String message = status != null 
                    ? "No users found with status: " + status.getDescription()
                    : "No users found";
                if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                    message += " matching search term: " + searchTerm;
                }
                ApiResponse apiResponse = new ApiResponse(true, message, users);
                response.getWriter().write(gson.toJson(apiResponse));
            } else {
                ApiResponse apiResponse = new ApiResponse(true, "Users retrieved successfully", users);
                response.getWriter().write(gson.toJson(apiResponse));
            }
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error retrieving users", e);
            
            ApiResponse apiResponse = new ApiResponse(false, "Failed to retrieve users: " + e.getMessage());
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
            String userId = requestData.get("userId");
            String newStatus = requestData.get("status");
            String reason = requestData.get("reason"); // Optional reason for status change
            
            if (userId == null || newStatus == null) {
                ApiResponse apiResponse = new ApiResponse(false, "User ID and new status are required");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(apiResponse));
                return;
            }
            
            UserStatus status;
            try {
                status = UserStatus.valueOf(newStatus.toUpperCase());
            } catch (IllegalArgumentException e) {
                ApiResponse apiResponse = new ApiResponse(false, "Invalid status value: " + newStatus);
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(gson.toJson(apiResponse));
                return;
            }
            
            boolean success = userService.updateUserStatus(userId, status, reason);
            
            if (success) {
                ApiResponse apiResponse = new ApiResponse(true, 
                    "User status updated to " + status.getDescription());
                response.getWriter().write(gson.toJson(apiResponse));
            } else {
                ApiResponse apiResponse = new ApiResponse(false, "Failed to update user status");
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.getWriter().write(gson.toJson(apiResponse));
            }
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error updating user status", e);
            ApiResponse apiResponse = new ApiResponse(false, 
                "Failed to update user status: " + e.getMessage());
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write(gson.toJson(apiResponse));
        }
    }
} 