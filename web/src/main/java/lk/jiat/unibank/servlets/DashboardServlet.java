package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.jiat.unibank.core.dto.DashboardResponse;
import lk.jiat.unibank.core.service.DashboardService;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDateTime;

@WebServlet(name = "DashboardServlet", urlPatterns = {"/api/dashboard"})
public class DashboardServlet extends HttpServlet {

    @EJB
    private DashboardService dashboardService;

    private final Gson gson;

    public DashboardServlet() {
        GsonBuilder gsonBuilder = new GsonBuilder();
        gsonBuilder.registerTypeAdapter(LocalDateTime.class, new LocalDateTimeAdapter());
        this.gson = gsonBuilder.create();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("isLoggedIn") == null || 
            !(Boolean) session.getAttribute("isLoggedIn")) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "User not logged in");
            return;
        }

        String accountIdStr = (String) session.getAttribute("accountId");
        String userIdStr = (String) session.getAttribute("userId");

        if (accountIdStr == null || userIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Account or user ID not found in session");
            return;
        }

        try {
            Long accountId = Long.parseLong(accountIdStr);
            Long userId = Long.parseLong(userIdStr);

            DashboardResponse dashboardData = dashboardService.getDashboardData(userId, accountId);

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");

            PrintWriter out = response.getWriter();
            out.print(gson.toJson(dashboardData));
            out.flush();

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid account or user ID format");
        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error fetching dashboard data");
        }
    }
} 