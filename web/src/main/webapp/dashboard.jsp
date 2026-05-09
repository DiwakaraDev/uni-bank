<%--
  Customer Dashboard Page
  UniBank Customer Dashboard
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Enhanced session validation with detailed logging
    Object isLoggedInObj = session.getAttribute("isLoggedIn");
    boolean isLoggedIn = false;

    // Handle different data types for isLoggedIn
    if (isLoggedInObj == null) {
        System.out.println("DEBUG: isLoggedInObj is null");
        isLoggedIn = false;
    } else if (isLoggedInObj instanceof Boolean) {
        isLoggedIn = (Boolean) isLoggedInObj;
        System.out.println("DEBUG: isLoggedInObj is Boolean: " + isLoggedIn);
    } else if (isLoggedInObj instanceof String) {
        String val = ((String) isLoggedInObj).trim().toLowerCase();
        isLoggedIn = val.equals("true") || val.equals("1") || val.equals("yes");
        System.out.println("DEBUG: isLoggedInObj is String: " + val + " -> " + isLoggedIn);
    } else {
        System.out.println("DEBUG: isLoggedInObj is " + isLoggedInObj.getClass().getName() + ": " + isLoggedInObj);
        isLoggedIn = false;
    }

    // Additional session validation
    String username = (String) session.getAttribute("username");
    String userEmail = (String) session.getAttribute("userEmail");

    // If critical session data is missing, treat as not logged in
    if (isLoggedIn && (username == null || userEmail == null)) {
        System.out.println("DEBUG: Session data incomplete - username: " + username + ", email: " + userEmail);
        isLoggedIn = false;
    }

    System.out.println("DEBUG: Final isLoggedIn status: " + isLoggedIn);

    // Redirect if not logged in
    if (!isLoggedIn) {
        System.out.println("DEBUG: Redirecting to login page");
        response.sendRedirect("login.jsp?error=session_expired");
        return;
    }

    String userFullName = (String) session.getAttribute("userFullName");
    String accountIdStr = (String) session.getAttribute("accountId");
    String userIdStr = (String) session.getAttribute("userId");

    // Convert to Integer if needed
    Integer accountId = null;
    Integer userId = null;

    if (accountIdStr != null && !accountIdStr.trim().isEmpty()) {
        try {
            accountId = Integer.parseInt(accountIdStr);
        } catch (NumberFormatException e) {
            accountId = null;
        }
    }

    if (userIdStr != null && !userIdStr.trim().isEmpty()) {
        try {
            userId = Integer.parseInt(userIdStr);
        } catch (NumberFormatException e) {
            userId = null;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - UniBank</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <!-- Toastify CSS -->
    <link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/toastify-js/src/toastify.min.css">
    <!-- Toastify JS -->
    <script type="text/javascript" src="https://cdn.jsdelivr.net/npm/toastify-js"></script>
    <!-- Toast Utilities -->
    <script src="assets/js/toast-utils.js"></script>
    <script src="assets/js/dashboard.js" defer></script>
    <style>
        body {
            opacity: 0;
            transition: opacity 0.5s ease-in-out;
        }
        body.loaded {
            opacity: 1;
        }
    </style>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        'bank-blue': '#1e40af',
                        'bank-light-blue': '#3b82f6',
                        'bank-gold': '#f59e0b'
                    }
                }
            }
        }
    </script>
</head>
<body class="bg-gray-50 min-h-screen">

<!-- Include Professional Navigation -->
<jsp:include page="WEB-INF/includes/navbar.jsp" />

<!-- Dashboard Content -->
<div class="py-12 px-4 sm:px-6 lg:px-8 pt-28">
    <div class="max-w-7xl mx-auto">
        <!-- Account Balance Overview -->
        <div class="bg-gradient-to-r from-bank-blue to-blue-800 shadow-xl rounded-lg p-8 mb-8 text-white">
            <div class="grid md:grid-cols-2 gap-8">
                <div>
                    <h2 class="text-2xl font-semibold mb-2">Total Balance</h2>
                    <div class="text-4xl font-bold mb-4">LKR 0.00</div>
                    <p class="text-blue-100">Last updated: <%= new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm").format(new java.util.Date()) %></p>
                </div>
                <div class="grid grid-cols-2 gap-4">
                    <div class="bg-white/10 rounded-lg p-4">
                        <p class="text-blue-100">Monthly Income</p>
                        <p class="text-2xl font-semibold">LKR 0.00</p>
                    </div>
                    <div class="bg-white/10 rounded-lg p-4">
                        <p class="text-blue-100">Monthly Expenses</p>
                        <p class="text-2xl font-semibold">LKR 0.00</p>
                    </div>
                </div>
            </div>
        </div>

        <!-- Main Dashboard Grid -->
        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8 mb-8">
            <!-- Left Column - Account Details and Actions -->
            <div class="lg:col-span-2 space-y-8">
                <!-- Quick Actions Grid -->
                <div class="grid grid-cols-2 sm:grid-cols-4 gap-4">
                    <a href="send-money.jsp" class="p-4 bg-white rounded-lg shadow-lg hover:shadow-xl transition-all flex flex-col items-center justify-center">
                        <div class="bg-blue-100 p-3 rounded-full mb-2">
                            <svg class="w-6 h-6 text-bank-blue" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 10l7-7m0 0l7 7m-7-7v18"></path>
                            </svg>
                        </div>
                        <span class="text-sm font-medium text-gray-900">Send Money</span>
                    </a>
                    <button class="p-4 bg-white rounded-lg shadow-lg hover:shadow-xl transition-all flex flex-col items-center justify-center">
                        <div class="bg-green-100 p-3 rounded-full mb-2">
                            <svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                            </svg>
                        </div>
                        <span class="text-sm font-medium text-gray-900">Request Money</span>
                    </button>
                    <button class="p-4 bg-white rounded-lg shadow-lg hover:shadow-xl transition-all flex flex-col items-center justify-center">
                        <div class="bg-purple-100 p-3 rounded-full mb-2">
                            <svg class="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-3 7h3m-3 4h3m-6-4h.01M9 16h.01"></path>
                            </svg>
                        </div>
                        <span class="text-sm font-medium text-gray-900">Bill Payments</span>
                    </button>
                    <button class="p-4 bg-white rounded-lg shadow-lg hover:shadow-xl transition-all flex flex-col items-center justify-center">
                        <div class="bg-yellow-100 p-3 rounded-full mb-2">
                            <svg class="w-6 h-6 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                            </svg>
                        </div>
                        <span class="text-sm font-medium text-gray-900">History</span>
                    </button>
                </div>

                <!-- Recent Transactions -->
                <div class="bg-white rounded-lg shadow-lg p-6">
                    <div class="flex justify-between items-center mb-6">
                        <h3 class="text-lg font-semibold text-gray-900">Recent Transactions</h3>
                        <button class="text-bank-blue hover:text-blue-700 text-sm font-medium">View All</button>
                    </div>
                    <div class="space-y-4">
                        <!-- Transaction Item -->
                        <div class="flex items-center justify-between p-4 hover:bg-gray-50 rounded-lg transition-colors">
                            <div class="flex items-center space-x-4">
                                <div class="bg-green-100 p-3 rounded-full">
                                    <svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 11l5-5m0 0l5 5m-5-5v12"></path>
                                    </svg>
                                </div>
                                <div>
                                    <p class="text-sm font-medium text-gray-900">Salary Deposit</p>
                                    <p class="text-xs text-gray-500">July 10, 2025</p>
                                </div>
                            </div>
                            <p class="text-sm font-semibold text-green-600">+ LKR 350,000.00</p>
                        </div>
                        <!-- More Transaction Items -->
                        <div class="flex items-center justify-between p-4 hover:bg-gray-50 rounded-lg transition-colors">
                            <div class="flex items-center space-x-4">
                                <div class="bg-red-100 p-3 rounded-full">
                                    <svg class="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 13l-5 5m0 0l-5-5m5 5V6"></path>
                                    </svg>
                                </div>
                                <div>
                                    <p class="text-sm font-medium text-gray-900">Utility Bill Payment</p>
                                    <p class="text-xs text-gray-500">July 12, 2025</p>
                                </div>
                            </div>
                            <p class="text-sm font-semibold text-red-600">- LKR 15,750.00</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Right Column - Account Info and Stats -->
            <div class="space-y-8">
                <!-- Account Information Card -->
                <div class="bg-white rounded-lg shadow-lg p-6">
                    <div class="flex items-center mb-6">
                        <div class="h-10 w-10 bg-bank-blue rounded-full flex items-center justify-center mr-3">
                            <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                            </svg>
                        </div>
                        <div>
                            <h3 class="text-lg font-semibold text-gray-900">Account Details</h3>
                            <p class="text-sm text-gray-500">Primary Savings Account</p>
                        </div>
                    </div>
                    <div class="space-y-3">
                        <div class="flex justify-between">
                            <span class="text-sm text-gray-500">Account Number</span>
                            <span class="text-sm font-medium text-gray-900">****-****-9012</span>
                        </div>
                        <div class="flex justify-between">
                            <span class="text-sm text-gray-500">Account Type</span>
                            <span class="text-sm font-medium text-gray-900">Savings Premium</span>
                        </div>
                        <div class="flex justify-between">
                            <span class="text-sm text-gray-500">Branch</span>
                            <span class="text-sm font-medium text-gray-900">Colombo Main</span>
                        </div>
                        <div class="flex justify-between">
                            <span class="text-sm text-gray-500">SWIFT Code</span>
                            <span class="text-sm font-medium text-gray-900">UBKLKA22</span>
                        </div>
                    </div>
                </div>

                <!-- Monthly Analytics Card -->
                <div class="bg-white rounded-lg shadow-lg p-6">
                    <h3 class="text-lg font-semibold text-gray-900 mb-4">Monthly Analytics</h3>
                    <div class="space-y-4">
                        <!-- Income Progress -->
                        <div>
                            <div class="flex justify-between mb-2">
                                <span class="text-sm text-gray-500">Income Target</span>
                                <span class="text-sm font-medium text-gray-900">85%</span>
                            </div>
                            <div class="h-2 bg-gray-200 rounded-full">
                                <div class="h-2 bg-green-500 rounded-full" style="width: 85%"></div>
                            </div>
                        </div>
                        <!-- Savings Progress -->
                        <div>
                            <div class="flex justify-between mb-2">
                                <span class="text-sm text-gray-500">Savings Goal</span>
                                <span class="text-sm font-medium text-gray-900">60%</span>
                            </div>
                            <div class="h-2 bg-gray-200 rounded-full">
                                <div class="h-2 bg-bank-blue rounded-full" style="width: 60%"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Additional Features Section -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-8 mb-8">
            <!-- Savings Goals -->
            <div class="bg-white rounded-lg shadow-lg p-6">
                <h3 class="text-lg font-semibold text-gray-900 mb-4">Savings Goals</h3>
                <div class="space-y-4">
                    <div>
                        <div class="flex justify-between mb-2">
                            <span class="text-sm font-medium">New Vehicle</span>
                            <span class="text-sm text-gray-500">LKR 2.5M / LKR 5M</span>
                        </div>
                        <div class="h-2 bg-gray-200 rounded-full">
                            <div class="h-2 bg-bank-blue rounded-full" style="width: 50%"></div>
                        </div>
                    </div>
                    <div>
                        <div class="flex justify-between mb-2">
                            <span class="text-sm font-medium">Emergency Fund</span>
                            <span class="text-sm text-gray-500">LKR 800K / LKR 1M</span>
                        </div>
                        <div class="h-2 bg-gray-200 rounded-full">
                            <div class="h-2 bg-green-500 rounded-full" style="width: 80%"></div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Upcoming Payments -->
            <div class="bg-white rounded-lg shadow-lg p-6">
                <h3 class="text-lg font-semibold text-gray-900 mb-4">Upcoming Payments</h3>
                <div class="space-y-4">
                    <div class="flex justify-between items-center">
                        <div>
                            <p class="text-sm font-medium">Electricity Bill</p>
                            <p class="text-xs text-gray-500">Due in 3 days</p>
                        </div>
                        <span class="text-sm font-medium text-red-600">LKR 12,500.00</span>
                    </div>
                    <div class="flex justify-between items-center">
                        <div>
                            <p class="text-sm font-medium">Internet Bill</p>
                            <p class="text-xs text-gray-500">Due in 5 days</p>
                        </div>
                        <span class="text-sm font-medium text-red-600">LKR 8,900.00</span>
                    </div>
                </div>
            </div>

            <!-- Quick Links -->
            <div class="bg-white rounded-lg shadow-lg p-6">
                <h3 class="text-lg font-semibold text-gray-900 mb-4">Quick Links</h3>
                <div class="grid grid-cols-2 gap-4">
                    <button class="flex items-center justify-center p-3 bg-gray-50 rounded-lg hover:bg-gray-100 transition-colors">
                        <span class="text-sm font-medium text-gray-700">Account Statement</span>
                    </button>
                    <button class="flex items-center justify-center p-3 bg-gray-50 rounded-lg hover:bg-gray-100 transition-colors">
                        <span class="text-sm font-medium text-gray-700">Cards</span>
                    </button>
                    <button class="flex items-center justify-center p-3 bg-gray-50 rounded-lg hover:bg-gray-100 transition-colors">
                        <span class="text-sm font-medium text-gray-700">Loans</span>
                    </button>
                    <button class="flex items-center justify-center p-3 bg-gray-50 rounded-lg hover:bg-gray-100 transition-colors">
                        <span class="text-sm font-medium text-gray-700">Settings</span>
                    </button>
                </div>
            </div>
        </div>

        <!-- Exchange Rates and Market Updates -->
        <div class="bg-white rounded-lg shadow-lg p-6 mb-8">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-lg font-semibold text-gray-900">Exchange Rates</h3>
                <p class="text-sm text-gray-500">Last updated: <%= new java.text.SimpleDateFormat("HH:mm").format(new java.util.Date()) %></p>
            </div>
            <div class="grid grid-cols-2 md:grid-cols-4 gap-6">
                <div class="p-4 bg-gray-50 rounded-lg">
                    <div class="flex items-center justify-between mb-2">
                        <span class="text-sm font-medium">USD/LKR</span>
                        <span class="text-xs text-green-600">+0.25%</span>
                    </div>
                    <p class="text-lg font-semibold">324.50</p>
                </div>
                <div class="p-4 bg-gray-50 rounded-lg">
                    <div class="flex items-center justify-between mb-2">
                        <span class="text-sm font-medium">EUR/LKR</span>
                        <span class="text-xs text-red-600">-0.15%</span>
                    </div>
                    <p class="text-lg font-semibold">356.75</p>
                </div>
                <div class="p-4 bg-gray-50 rounded-lg">
                    <div class="flex items-center justify-between mb-2">
                        <span class="text-sm font-medium">GBP/LKR</span>
                        <span class="text-xs text-green-600">+0.10%</span>
                    </div>
                    <p class="text-lg font-semibold">415.30</p>
                </div>
                <div class="p-4 bg-gray-50 rounded-lg">
                    <div class="flex items-center justify-between mb-2">
                        <span class="text-sm font-medium">AUD/LKR</span>
                        <span class="text-xs text-red-600">-0.20%</span>
                    </div>
                    <p class="text-lg font-semibold">218.90</p>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Include Professional Footer -->
<jsp:include page="WEB-INF/includes/footer.jsp" />

<script>
    window.addEventListener('load', function() {
        document.body.classList.add('loaded');
    });
</script>
</body>
</html>
