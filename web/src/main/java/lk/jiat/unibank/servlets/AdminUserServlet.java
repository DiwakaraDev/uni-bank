package lk.jiat.unibank.servlets;

import com.google.gson.*;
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
import lk.jiat.unibank.core.exception.ValidationException;
import jakarta.persistence.EntityManager;

import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.time.LocalDateTime;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import com.google.gson.JsonSerializer;
import com.google.gson.JsonElement;
import com.google.gson.JsonPrimitive;
import com.google.gson.JsonSerializationContext;
import java.lang.reflect.Type;

@WebServlet("/api/admin/users/*")
public class AdminUserServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(AdminUserServlet.class.getName());
    private final Gson gson;
    
    @EJB
    private UserService userService;

    public AdminUserServlet() {
        this.gson = new GsonBuilder()
            .registerTypeAdapter(LocalDateTime.class, new LocalDateTimeAdapter())
            .registerTypeAdapter(LocalDate.class, new JsonSerializer<LocalDate>() {
                @Override
                public JsonElement serialize(LocalDate date, Type type, JsonSerializationContext context) {
                    return date == null ? JsonNull.INSTANCE : new JsonPrimitive(date.toString());
                }
            })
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
            .create();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        
        try {
            String pathInfo = request.getPathInfo();
            if (pathInfo == null || pathInfo.equals("/")) {
                throw new ValidationException("User ID is required");
            }
            
            String userId = pathInfo.substring(1); // Remove leading slash
            
            User user = userService.getUserById(userId);
            
            if (user != null) {
                ApiResponse apiResponse = new ApiResponse(true, "User details retrieved successfully", user);
                response.getWriter().write(gson.toJson(apiResponse));
            } else {
                ApiResponse apiResponse = new ApiResponse(false, "User not found");
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write(gson.toJson(apiResponse));
            }
            
        } catch (ValidationException e) {
            LOGGER.log(Level.WARNING, "Validation error", e);
            ApiResponse apiResponse = new ApiResponse(false, e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(gson.toJson(apiResponse));
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error retrieving user details", e);
            ApiResponse apiResponse = new ApiResponse(false, "Failed to retrieve user details");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write(gson.toJson(apiResponse));
        }
    }
} 