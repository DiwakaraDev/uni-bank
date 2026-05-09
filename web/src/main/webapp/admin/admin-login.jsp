<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Only redirect if already logged in and not coming from a failed login attempt
    if (session != null && Boolean.TRUE.equals(session.getAttribute("isLoggedIn")) && 
        Boolean.TRUE.equals(session.getAttribute("isAdmin")) &&
        request.getParameter("error") == null) {
        response.sendRedirect(request.getContextPath() + "/admin/admin-dashboard.jsp");
        return;
    }

    // Get error message if any
    String error = request.getParameter("error");
    String errorMessage = "";
    if ("true".equals(error)) {
        errorMessage = "Invalid credentials. Please try again.";
    } else if ("session".equals(error)) {
        errorMessage = "Your session has expired. Please login again.";
    } else if ("unauthorized".equals(error)) {
        errorMessage = "You are not authorized to access this area.";
    } else if ("session_invalid".equals(error)) {
        errorMessage = "Invalid session. Please login again.";
    } else if ("access_denied".equals(error)) {
        errorMessage = "Access denied. Admin privileges required.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - UniBank</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/glass-navbar.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/toastify-js/src/toastify.min.css">
    <script type="text/javascript" src="https://cdn.jsdelivr.net/npm/toastify-js"></script>
</head>
<body class="bg-gradient-to-br from-blue-900 via-blue-800 to-blue-900 min-h-screen">
    <div class="container mx-auto px-4 h-screen flex items-center justify-center">
        <div class="max-w-md w-full bg-white bg-opacity-10 backdrop-filter backdrop-blur-lg rounded-xl shadow-2xl p-8 space-y-6">
            <div class="text-center">
                <h1 class="text-3xl font-bold text-white mb-2">Admin Portal</h1>
                <p class="text-blue-200">Secure access to UniBank administration</p>
                <% if (!errorMessage.isEmpty()) { %>
                    <div class="mt-4 p-3 bg-red-500 bg-opacity-20 rounded-lg">
                        <p class="text-red-300"><%= errorMessage %></p>
                    </div>
                <% } %>
            </div>

            <form id="loginForm" class="space-y-6">
                <div class="form-group">
                    <label for="username" class="block text-sm font-medium text-blue-200">Username or Email</label>
                    <div class="mt-1 relative">
                        <span class="absolute inset-y-0 left-0 pl-3 flex items-center text-blue-200">
                            <i class="fas fa-user"></i>
                        </span>
                        <input type="text" id="username" name="username" required
                               class="block w-full pl-10 pr-3 py-2 border border-blue-300 rounded-md bg-white bg-opacity-10 text-white placeholder-blue-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                               placeholder="Enter your username or email">
                    </div>
                </div>

                <div class="form-group">
                    <label for="password" class="block text-sm font-medium text-blue-200">Password</label>
                    <div class="mt-1 relative">
                        <span class="absolute inset-y-0 left-0 pl-3 flex items-center text-blue-200">
                            <i class="fas fa-lock"></i>
                        </span>
                        <input type="password" id="password" name="password" required
                               class="block w-full pl-10 pr-10 py-2 border border-blue-300 rounded-md bg-white bg-opacity-10 text-white placeholder-blue-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                               placeholder="Enter your password">
                        <button type="button" id="togglePassword" 
                                class="absolute inset-y-0 right-0 pr-3 flex items-center text-blue-200 hover:text-blue-100">
                            <i class="fas fa-eye"></i>
                        </button>
                    </div>
                </div>

                <div class="flex items-center">
                    <input type="checkbox" id="remember" name="remember"
                           class="h-4 w-4 text-blue-600 focus:ring-blue-500 border-blue-300 rounded bg-white bg-opacity-10">
                    <label for="remember" class="ml-2 block text-sm text-blue-200">Remember me</label>
                </div>

                <div>
                    <button type="submit"
                            class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500 transition-colors duration-200">
                        Sign In
                        <div class="loading-spinner hidden ml-2">
                            <i class="fas fa-spinner fa-spin"></i>
                        </div>
                    </button>
                </div>
            </form>

            <div class="text-center">
                <p class="text-sm text-blue-200">
                    Return to <a href="${pageContext.request.contextPath}/index.jsp" class="font-medium text-blue-400 hover:text-blue-300">Home Page</a>
                </p>
            </div>
        </div>
    </div>

    <!-- Toast Container -->
    <div id="toastContainer" class="fixed bottom-4 right-4 z-50"></div>

    <!-- Scripts -->
    <script>
        // Set context path for use in JavaScript
        window.contextPath = '${pageContext.request.contextPath}';
    </script>
    <script src="${pageContext.request.contextPath}/assets/js/toast-utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/adminLogin.js"></script>
</body>
</html> 