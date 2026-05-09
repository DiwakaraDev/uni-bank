<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.logging.Logger" %>
<%
    Logger logger = Logger.getLogger("pending-approvals.jsp");

    // Session validation
    String sessionId = session.getId();
    Object isLoggedIn = session.getAttribute("isLoggedIn");
    Object isAdmin = session.getAttribute("isAdmin");
    Object userRole = session.getAttribute("userRole");
    Object userId = session.getAttribute("userId");
    Object username = session.getAttribute("username");
    
    if (session == null || !Boolean.TRUE.equals(isLoggedIn) || !Boolean.TRUE.equals(isAdmin) || 
        !"ADMIN".equals(userRole) || userId == null || username == null) {
        response.sendRedirect(request.getContextPath() + "/admin/admin-login.jsp?error=session_invalid");
        return;
    }

    String userFullName = (String) session.getAttribute("userFullName");
    String userEmail = (String) session.getAttribute("userEmail");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pending Approvals - UniBank Admin</title>
    
    <!-- Include Common Admin Header -->
    <jsp:include page="/WEB-INF/includes/admin-header.jsp" />
</head>
<body class="bg-gray-50 font-sans">
    <div class="flex h-screen">
        <!-- Include Universal Sidebar -->
        <jsp:include page="/WEB-INF/includes/admin-sidebar.jsp" />
        
        <!-- Main Content -->
        <div class="flex-1 lg:ml-64 ml-0 transition-all duration-300 main-content" id="main-content">
            <!-- Header -->
            <header class="bg-white shadow-sm px-6 py-4">
                <div class="flex items-center justify-between">
                    <div class="flex items-center space-x-4">
                        <button id="sidebar-toggle" class="p-2 rounded-lg hover:bg-gray-100 lg:hidden">
                            <i class="fas fa-bars text-gray-600"></i>
                        </button>
                        <h2 class="text-xl font-semibold text-gray-800">Pending Approvals</h2>
                    </div>
                    
                    <div class="flex items-center space-x-4">
                        <div class="relative">
                            <input type="text" id="search-input" placeholder="Search users..." 
                                   class="w-64 pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-sky-600">
                            <i class="fas fa-search absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400"></i>
                        </div>
                        
                        <div class="flex items-center space-x-3">
                            <div class="w-8 h-8 bg-sky-600 rounded-full flex items-center justify-center">
                                <i class="fas fa-user text-white"></i>
                            </div>
                            <div class="text-sm">
                                <p class="font-medium text-gray-800"><%= userFullName != null ? userFullName : "Admin User" %></p>
                                <p class="text-gray-500"><%= userEmail != null ? userEmail : "admin@unibank.com" %></p>
                            </div>
                        </div>
                    </div>
                </div>
            </header>
            
            <!-- Main Content -->
            <main class="p-6">
                <!-- Header Section -->
                <div class="mb-6">
                    <div class="flex items-center justify-between">
                        <div>
                            <h1 class="text-2xl font-semibold text-gray-900">User Registration Approvals</h1>
                            <p class="mt-1 text-sm text-gray-600">Review and manage pending user registrations</p>
                        </div>
                        <div class="flex items-center space-x-3">
                            <select id="status-filter" class="bg-white border border-gray-300 text-gray-900 text-sm rounded-lg focus:ring-blue-500 focus:border-blue-500 block p-2.5">
                                <option value="All Status">All Status</option>
                                <option value="Pending">Pending</option>
                                <option value="Active">Active</option>
                                <option value="Suspended">Suspended</option>
                                <option value="Deactivated">Deactivated</option>
                            </select>
                            <button id="refresh-btn" class="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors">
                                <i class="fas fa-sync-alt mr-2"></i>Refresh
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Users Table -->
                <div class="bg-white rounded-lg shadow-md overflow-hidden">
                    <div class="overflow-x-auto">
                        <table class="w-full text-sm text-left text-gray-500">
                            <thead class="text-xs text-gray-700 uppercase bg-gray-50">
                                <tr>
                                    <th scope="col" class="px-6 py-3">Name</th>
                                    <th scope="col" class="px-6 py-3">Email</th>
                                    <th scope="col" class="px-6 py-3">Phone</th>
                                    <th scope="col" class="px-6 py-3">Registration Date</th>
                                    <th scope="col" class="px-6 py-3">Status</th>
                                    <th scope="col" class="px-6 py-3">Actions</th>
                                </tr>
                            </thead>
                            <tbody id="pending-users-table">
                                <!-- Table rows will be dynamically populated -->
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- Loading State -->
                <div id="loading-state" class="hidden">
                    <div class="flex items-center justify-center p-8">
                        <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
                    </div>
                </div>

                <!-- Empty State -->
                <div id="empty-state" class="hidden">
                    <div class="text-center p-8">
                        <div class="text-gray-500">
                            <i class="fas fa-inbox text-4xl mb-4"></i>
                            <p>No pending approvals found</p>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- User Details Modal -->
    <div id="user-details-modal" class="fixed inset-0 bg-gray-900 bg-opacity-50 backdrop-blur-sm hidden overflow-y-auto h-full w-full z-50">
        <div class="relative top-10 mx-auto p-8 border w-full max-w-3xl shadow-2xl rounded-xl bg-white">
            <div class="flex justify-between items-center mb-6 pb-4 border-b border-gray-200">
                <div>
                    <h3 class="text-2xl font-semibold text-gray-800">User Details</h3>
                    <p class="text-sm text-gray-500 mt-1">View and manage user information</p>
                </div>
                <button class="modal-close text-gray-400 hover:text-gray-500 transition-colors">
                    <i class="fas fa-times text-xl"></i>
                </button>
            </div>
            <div id="user-details-content" class="space-y-6">
                <!-- User details will be dynamically populated -->
            </div>
            <div class="mt-8 pt-4 border-t border-gray-200 flex justify-end">
                <button class="modal-close px-6 py-2.5 bg-white border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors duration-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-500">
                    Close
                </button>
            </div>
        </div>
    </div>

    <!-- Toast Container -->
    <div id="toast-container" class="fixed bottom-4 right-4 z-50"></div>

    <!-- Scripts -->
    <script>
        // Set context path for use in JavaScript
        window.contextPath = '${pageContext.request.contextPath}';
    </script>
    <!-- Load toast utilities first -->
    <script src="${pageContext.request.contextPath}/assets/js/toast-utils.js"></script>
    <!-- Then load pending approvals specific scripts -->
    <script src="${pageContext.request.contextPath}/assets/js/pendingApprovals.js"></script>
</body>
</html> 