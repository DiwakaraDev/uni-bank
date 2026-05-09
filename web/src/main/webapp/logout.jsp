<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Get the session without creating a new one if it doesn't exist
    HttpSession currentSession = request.getSession(false);
    
    // Invalidate the session if it exists
    if (currentSession != null) {
        String username = (String) currentSession.getAttribute("username");
        if (username != null) {
            // Log the logout action
            java.util.logging.Logger.getLogger("logout.jsp").info("User logging out: " + username);
        }
        currentSession.invalidate();
    }

    // Clear any authentication cookies if they exist
    Cookie[] cookies = request.getCookies();
    if (cookies != null) {
        for (Cookie cookie : cookies) {
            if (cookie.getName().equals("JSESSIONID")) {
                cookie.setMaxAge(0);
                cookie.setValue(null);
                cookie.setPath(request.getContextPath());
                response.addCookie(cookie);
                break;
            }
        }
    }

    // Redirect to login page
    response.sendRedirect("login.jsp?logout=true");
%>
