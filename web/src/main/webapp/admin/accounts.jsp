<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.logging.Logger" %>
<%
    Logger logger = Logger.getLogger("accounts.jsp");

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
    <title>Account Management - UniBank Admin</title>
    
    <!-- Include Common Admin Header -->
    <jsp:include page="/WEB-INF/includes/admin-header.jsp" />
    
    <style>
        /* Modal styles */
        .modal-backdrop {
            backdrop-filter: blur(4px);
            -webkit-backdrop-filter: blur(4px);
            background-color: rgba(0, 0, 0, 0.5);
            transition: all 0.3s ease;
        }
        
        .modal-content {
            transform: scale(0.95);
            opacity: 0;
            transition: all 0.3s ease;
        }
        
        .modal-active .modal-content {
            transform: scale(1);
            opacity: 1;
        }
        
        .modal-active {
            visibility: visible;
            opacity: 1;
        }
    </style>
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
                        <h2 class="text-xl font-semibold text-gray-800">Account Management</h2>
                    </div>
                    
                    <div class="flex items-center space-x-4">
                        <div class="relative">
                            <input type="text" id="search-input" placeholder="Search accounts..." 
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
            
            <!-- Account Management Content -->
            <main class="p-6">
                <!-- Action Buttons -->
                <div class="mb-6 flex justify-between items-center">
                    <div class="flex space-x-4">
                        <button class="bg-sky-600 text-white px-4 py-2 rounded-lg hover:bg-sky-700 transition-colors flex items-center space-x-2">
                            <i class="fas fa-plus"></i>
                            <span>Create Account</span>
                        </button>
                        <select id="status-filter" class="bg-white border border-gray-300 text-gray-900 text-sm rounded-lg focus:ring-blue-500 focus:border-blue-500 block p-2.5">
                            <option value="All Status">All Status</option>
                            <option value="Pending">Pending</option>
                            <option value="Active">Active</option>
                            <option value="Inactive">Inactive</option>
                            <option value="Suspended">Suspended</option>
                            <option value="Closed">Closed</option>
                            <option value="Blocked">Blocked</option>
                        </select>
                        <button id="refresh-btn" class="bg-gray-100 text-gray-700 px-4 py-2 rounded-lg hover:bg-gray-200 transition-colors flex items-center space-x-2">
                            <i class="fas fa-sync-alt"></i>
                            <span>Refresh</span>
                        </button>
                    </div>
                    <div>
                        <button class="bg-gray-100 text-gray-700 px-4 py-2 rounded-lg hover:bg-gray-200 transition-colors flex items-center space-x-2">
                            <i class="fas fa-download"></i>
                            <span>Export</span>
                        </button>
                    </div>
                </div>

                <!-- Account Table -->
                <div class="bg-white rounded-lg shadow overflow-hidden">
                    <table class="min-w-full divide-y divide-gray-200">
                        <thead class="bg-gray-50">
                            <tr>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Account Number</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Account Type</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Customer</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Balance</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="accounts-table">
                            <!-- Table rows will be dynamically populated -->
                        </tbody>
                    </table>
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
                            <p>No accounts found</p>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- Account Details Modal -->
    <div id="account-details-modal" class="fixed inset-0 z-50 overflow-y-auto h-full w-full hidden modal-backdrop">
        <div class="relative top-20 mx-auto p-5 border w-11/12 md:w-3/4 lg:w-1/2 shadow-lg rounded-md bg-white modal-content">
            <div class="flex justify-between items-center mb-4">
                <h3 class="text-lg font-semibold text-gray-900">Account Details</h3>
                <button class="modal-close text-gray-400 hover:text-gray-500">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div id="account-details-content" class="space-y-6">
                <!-- Content will be dynamically populated -->
            </div>
        </div>
    </div>
    
    <!-- Scripts -->
    <script>
        // Set context path for use in JavaScript
        window.contextPath = '${pageContext.request.contextPath}';
    </script>
    <!-- Load toast utilities first -->
    <script src="${pageContext.request.contextPath}/assets/js/toast-utils.js"></script>
    <!-- Then load admin specific scripts -->
    <script src="${pageContext.request.contextPath}/assets/js/adminAccounts.js"></script>
</body>
</html> 