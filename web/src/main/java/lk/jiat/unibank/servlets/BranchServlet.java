package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.jiat.unibank.core.dto.BranchDto;
import lk.jiat.unibank.core.dto.BranchResponse;
import lk.jiat.unibank.core.exception.ValidationException;
import lk.jiat.unibank.core.service.BranchService;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name = "BranchServlet", urlPatterns = {"/BranchServlet", "/api/branches"})
public class BranchServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(BranchServlet.class.getName());

    @EJB
    private BranchService branchService;

    private Gson gson;

    @Override
    public void init() throws ServletException {
        super.init();
        this.gson = new GsonBuilder()
                .registerTypeAdapter(LocalDateTime.class, new LocalDateTimeAdapter())
                .setPrettyPrinting()
                .create();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        setCorsHeaders(response);

        BranchResponse branchResponse;

        try {
            String action = request.getParameter("action");
            String location = request.getParameter("location");
            String branchIdStr = request.getParameter("id");

            LOGGER.info("Processing branch request - Action: " + action + ", Location: " + location + ", ID: " + branchIdStr);

            if ("count".equals(action)) {
                handleCountRequest(response);
                return;
            } else if ("checkActive".equals(action) && branchIdStr != null) {
                handleActiveCheckRequest(response, branchIdStr);
                return;
            } else if (branchIdStr != null) {
                handleSingleBranchRequest(response, branchIdStr);
                return;
            }

            List<BranchDto> branches;

            if (location != null && !location.trim().isEmpty()) {
                branches = branchService.getBranchesByLocation(location.trim());
                LOGGER.info("Retrieved " + branches.size() + " branches for location: " + location);
            } else {
                branches = branchService.getAllActiveBranches();
                LOGGER.info("Retrieved " + branches.size() + " active branches");
            }

            branchResponse = new BranchResponse(true, "Branches loaded successfully", branches);

        } catch (ValidationException e) {
            LOGGER.log(Level.WARNING, "Validation error while processing branch request", e);
            branchResponse = new BranchResponse(false, e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected error while processing branch request", e);
            branchResponse = new BranchResponse(false, "Internal server error occurred");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }

        response.getWriter().write(gson.toJson(branchResponse));
    }

    private void handleCountRequest(HttpServletResponse response) throws IOException {
        try {
            long count = branchService.getActiveBranchCount();
            BranchResponse countResponse = new BranchResponse(true, "Branch count retrieved successfully");
            countResponse.setTotalCount((int) count);
            response.getWriter().write(gson.toJson(countResponse));
        } catch (ValidationException e) {
            BranchResponse errorResponse = new BranchResponse(false, e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(gson.toJson(errorResponse));
        }
    }

    private void handleActiveCheckRequest(HttpServletResponse response, String branchIdStr) throws IOException {
        try {
            Long branchId = Long.parseLong(branchIdStr);
            boolean isActive = branchService.isBranchActive(branchId);

            BranchResponse activeResponse = new BranchResponse(true,
                    isActive ? "Branch is active" : "Branch is not active");
            response.getWriter().write(gson.toJson(activeResponse));

        } catch (NumberFormatException e) {
            BranchResponse errorResponse = new BranchResponse(false, "Invalid branch ID format");
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(gson.toJson(errorResponse));
        } catch (ValidationException e) {
            BranchResponse errorResponse = new BranchResponse(false, e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(gson.toJson(errorResponse));
        }
    }

    private void handleSingleBranchRequest(HttpServletResponse response, String branchIdStr) throws IOException {
        try {
            Long branchId = Long.parseLong(branchIdStr);
            BranchDto branch = branchService.getBranchById(branchId);

            BranchResponse singleResponse = new BranchResponse(true, "Branch retrieved successfully");
            singleResponse.setBranches(List.of(branch));
            response.getWriter().write(gson.toJson(singleResponse));

        } catch (NumberFormatException e) {
            BranchResponse errorResponse = new BranchResponse(false, "Invalid branch ID format");
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(gson.toJson(errorResponse));
        } catch (ValidationException e) {
            BranchResponse errorResponse = new BranchResponse(false, e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(gson.toJson(errorResponse));
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    @Override
    protected void doOptions(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setCorsHeaders(response);
        response.setStatus(HttpServletResponse.SC_OK);
    }

    private void setCorsHeaders(HttpServletResponse response) {
        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
        response.setHeader("Access-Control-Max-Age", "3600");
    }
}
