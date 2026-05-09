<%--
  Created by IntelliJ IDEA.
  User: PaTHuM
  Date: 7/18/2025
  Time: 4:43 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.logging.Logger" %>
<%
    Logger logger = Logger.getLogger("admin-dashboard.jsp");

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
    <title>UniBank Admin Dashboard</title>
    
    <!-- Include Common Admin Header -->
    <jsp:include page="/WEB-INF/includes/admin-header.jsp" />
    
    <style>
        .sidebar-transition { transition: all 0.3s ease; }
        body { overflow: hidden; }
        #sidebar { overflow-y: auto; height: 100vh; }
        .main-content { overflow-y: auto; height: 100vh; display: flex; flex-direction: column; }
        .main-content header { flex-shrink: 0; }
        .main-content main { flex-grow: 1; overflow-y: auto; padding: 1.5rem; }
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
                        <h2 class="text-xl font-semibold text-gray-800">Admin Dashboard</h2>
                    </div>
                    
                    <div class="flex items-center space-x-4">
                        <div class="relative">
                            <input type="text" placeholder="Search..." 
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
            
            <!-- Dashboard Content -->
            <main class="p-6">
                <!-- Stats Cards -->
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
                    <!-- Total Users Card -->
                    <div class="bg-white rounded-lg shadow p-6">
                        <div class="flex items-center justify-between">
                            <div>
                                <p class="text-sm font-medium text-gray-600">Total Users</p>
                                <p class="text-2xl font-bold text-gray-900" id="total-users">0</p>
                            </div>
                            <div class="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center">
                                <i class="fas fa-users text-blue-600 text-xl"></i>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Pending Users Card -->
                    <div class="bg-white rounded-lg shadow p-6">
                        <div class="flex items-center justify-between">
                            <div>
                                <p class="text-sm font-medium text-gray-600">Pending Users</p>
                                <p class="text-2xl font-bold text-gray-900" id="pending-users">0</p>
                                <p class="text-sm text-orange-600 mt-1">
                                    <i class="fas fa-clock"></i> Awaiting Approval
                                </p>
                            </div>
                            <div class="w-12 h-12 bg-orange-100 rounded-lg flex items-center justify-center">
                                <i class="fas fa-user-clock text-orange-600 text-xl"></i>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Total Accounts Card -->
                    <div class="bg-white rounded-lg shadow p-6">
                        <div class="flex items-center justify-between">
                            <div>
                                <p class="text-sm font-medium text-gray-600">Total Accounts</p>
                                <p class="text-2xl font-bold text-gray-900" id="total-accounts">0</p>
                            </div>
                            <div class="w-12 h-12 bg-green-100 rounded-lg flex items-center justify-center">
                                <i class="fas fa-credit-card text-green-600 text-xl"></i>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Total Balance Card -->
                    <div class="bg-white rounded-lg shadow p-6">
                        <div class="flex items-center justify-between">
                            <div>
                                <p class="text-sm font-medium text-gray-600">Total Balance</p>
                                <p class="text-2xl font-bold text-gray-900" id="total-balance">LKR 0.00</p>
                            </div>
                            <div class="w-12 h-12 bg-yellow-100 rounded-lg flex items-center justify-center">
                                <i class="fas fa-dollar-sign text-yellow-600 text-xl"></i>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Total Transactions Card -->
                    <div class="bg-white rounded-lg shadow p-6">
                        <div class="flex items-center justify-between">
                            <div>
                                <p class="text-sm font-medium text-gray-600">Total Transactions</p>
                                <p class="text-2xl font-bold text-gray-900" id="total-transactions">0</p>
                            </div>
                            <div class="w-12 h-12 bg-purple-100 rounded-lg flex items-center justify-center">
                                <i class="fas fa-exchange-alt text-purple-600 text-xl"></i>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- Recent Activities and Quick Actions -->
                <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
                    <!-- Recent Activities -->
                    <div class="lg:col-span-2 bg-white rounded-lg shadow p-6">
                        <h3 class="text-lg font-semibold text-gray-800 mb-4">Recent Activities</h3>
                        <div class="space-y-4">
                            <!-- Activity items -->
                            <div class="flex items-center space-x-4 p-3 bg-gray-50 rounded-lg">
                                <div class="w-8 h-8 bg-blue-100 rounded-full flex items-center justify-center">
                                    <i class="fas fa-user-plus text-blue-600"></i>
                                </div>
                                <div class="flex-1">
                                    <p class="text-sm font-medium text-gray-800">New customer registration</p>
                                    <p class="text-xs text-gray-500">John Doe registered a new account</p>
                                </div>
                                <span class="text-xs text-gray-500">2 min ago</span>
                            </div>
                            
                            <div class="flex items-center space-x-4 p-3 bg-gray-50 rounded-lg">
                                <div class="w-8 h-8 bg-green-100 rounded-full flex items-center justify-center">
                                    <i class="fas fa-dollar-sign text-green-600"></i>
                                </div>
                                <div class="flex-1">
                                    <p class="text-sm font-medium text-gray-800">Large deposit received</p>
                                    <p class="text-xs text-gray-500">$50,000 deposited to account #1234</p>
                                </div>
                                <span class="text-xs text-gray-500">5 min ago</span>
                            </div>
                            
                            <div class="flex items-center space-x-4 p-3 bg-gray-50 rounded-lg">
                                <div class="w-8 h-8 bg-yellow-100 rounded-full flex items-center justify-center">
                                    <i class="fas fa-file-alt text-yellow-600"></i>
                                </div>
                                <div class="flex-1">
                                    <p class="text-sm font-medium text-gray-800">Loan application submitted</p>
                                    <p class="text-xs text-gray-500">Personal loan for $25,000</p>
                                </div>
                                <span class="text-xs text-gray-500">15 min ago</span>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Quick Actions -->
                    <div class="bg-white rounded-lg shadow p-6">
                        <h3 class="text-lg font-semibold text-gray-800 mb-4">Quick Actions</h3>
                        <div class="space-y-3">
                            <button class="w-full flex items-center space-x-3 px-4 py-3 bg-sky-600 text-white rounded-lg hover:bg-sky-700 transition-colors">
                                <i class="fas fa-user-plus"></i>
                                <span>Add New Customer</span>
                            </button>
                            
                            <a href="pending-approvals.jsp" id="pending-approvals-btn" class="w-full flex items-center justify-between px-4 py-3 bg-amber-600 text-white rounded-lg hover:bg-amber-700 transition-colors">
                                <div class="flex items-center space-x-3">
                                    <i class="fas fa-user-clock"></i>
                                    <span>Pending Approval Users</span>
                                </div>
                                <span id="pending-approvals-count" class="bg-amber-500 text-white text-xs font-medium px-2.5 py-0.5 rounded-full">0</span>
                            </a>

                            <a href="accounts.jsp" id="pending-accounts-btn" class="w-full flex items-center justify-between px-4 py-3 bg-orange-600 text-white rounded-lg hover:bg-orange-700 transition-colors">
                                <div class="flex items-center space-x-3">
                                    <i class="fas fa-credit-card-alt"></i>
                                    <span>Pending Approval Accounts</span>
                                </div>
                                <span id="pending-accounts-count" class="bg-orange-500 text-white text-xs font-medium px-2.5 py-0.5 rounded-full">0</span>
                            </a>
                        </div>
                        
                        <!-- System Status -->
                        <div class="mt-6 p-4 bg-gray-50 rounded-lg">
                            <h4 class="font-semibold text-gray-800 mb-2">System Status</h4>
                            <div class="flex items-center space-x-2">
                                <div class="w-3 h-3 bg-green-500 rounded-full animate-pulse"></div>
                                <span class="text-sm text-gray-600">All systems operational</span>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="flex flex-col space-y-4">
                    <!-- Add this new button -->
                    <button id="calculateInterestBtn" 
                            class="mt-6 md:w-auto w-full flex items-center justify-center space-x-2 px-4 py-2 text-sm bg-gradient-to-r from-indigo-600 to-blue-600 text-white font-semibold rounded-lg shadow-md hover:from-indigo-700 hover:to-blue-700 transition-all duration-200 transform hover:scale-[1.02] focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2">
                        <i class="fas fa-calculator text-sm"></i>
                        <span>Calculate Monthly Interest</span>
                        <i class="fas fa-chevron-right text-sm"></i>
                    </button>
                </div>
            </main>
        </div>
    </div>
    
    <!-- Toast Container -->
    <div id="toastContainer" class="fixed bottom-4 right-4 z-50"></div>

    <!-- Scripts -->
    <script>
        // Set context path for use in JavaScript
        window.contextPath = '${pageContext.request.contextPath}';
    </script>
    <!-- Load toast utilities first -->
    <script src="${pageContext.request.contextPath}/assets/js/toast-utils.js"></script>
    <!-- Then load admin specific scripts -->
    <script src="${pageContext.request.contextPath}/assets/js/adminDashboard.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/adminLogout.js"></script>
</body>
</html>
