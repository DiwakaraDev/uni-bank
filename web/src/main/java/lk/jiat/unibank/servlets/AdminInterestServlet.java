package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.jiat.unibank.core.dto.ResponsDTO;
import lk.jiat.unibank.core.service.InterestService;
import jakarta.annotation.security.RolesAllowed;

import java.io.IOException;

@WebServlet("/admin/api/interest/calculate")
@RolesAllowed("ADMIN")
public class AdminInterestServlet extends HttpServlet {
    
    @EJB
    private InterestService interestService;
    
    private final Gson gson = new Gson();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        
        try {
            ResponsDTO result = interestService.calculateAndApplyMonthlyInterest();
            response.getWriter().write(gson.toJson(result));
            
        } catch (Exception e) {
            ResponsDTO errorResponse = new ResponsDTO(false, "Error processing interest: " + e.getMessage());
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write(gson.toJson(errorResponse));
        }
    }
} 