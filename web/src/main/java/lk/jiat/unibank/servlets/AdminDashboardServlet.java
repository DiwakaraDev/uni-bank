package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.jiat.unibank.core.dto.AdminDashboardResponse;
import lk.jiat.unibank.core.service.AdminDashboardService;
import jakarta.ejb.EJB;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard-data"})
public class AdminDashboardServlet extends HttpServlet {

    @EJB
    private AdminDashboardService adminDashboardService;

    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            AdminDashboardResponse dashboardData = adminDashboardService.getDashboardData();
            
            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");
            
            PrintWriter out = resp.getWriter();
            out.print(gson.toJson(dashboardData));
            out.flush();
            
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\": \"" + e.getMessage() + "\"}");
        }
    }
}
