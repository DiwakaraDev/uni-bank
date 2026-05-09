<%--
  Account Details Page
  UniBank Customer Account Details
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Check if user is logged in
    if (session.getAttribute("isLoggedIn") == null || !(Boolean)session.getAttribute("isLoggedIn")) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String username = (String) session.getAttribute("username");
    String userFullName = (String) session.getAttribute("userFullName");
    String userEmail = (String) session.getAttribute("userEmail");
    Integer accountId = (Integer) session.getAttribute("accountId");
    Integer userId = (Integer) session.getAttribute("userId");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Account Details - UniBank</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <!-- Glass Navbar CSS -->
    <link rel="stylesheet" href="assets/css/glass-navbar.css">
    <!-- Toastify CSS -->
    <link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/toastify-js/src/toastify.min.css">
    <!-- Toastify JS -->
    <script type="text/javascript" src="https://cdn.jsdelivr.net/npm/toastify-js"></script>
    <!-- Toast Utilities -->
    <script src="assets/js/toast-utils.js"></script>
    <style>
        body {
            opacity: 0;
            transition: opacity 0.5s ease-in-out;
        }
        body.loaded {
            opacity: 1;
        }
        .balance-card {
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            position: relative;
            overflow: hidden;
        }
        .balance-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="2" fill="rgba(255,255,255,0.1)"/></svg>');
            background-size: 50px 50px;
            opacity: 0.1;
        }
        .account-status-active {
            background-color: #10b981;
        }
        .account-status-inactive {
            background-color: #ef4444;
        }
        .account-status-pending {
            background-color: #f59e0b;
        }
        .glassmorphism {
            backdrop-filter: blur(16px) saturate(180%);
            background-color: rgba(255, 255, 255, 0.75);
            border: 1px solid rgba(255, 255, 255, 0.125);
        }
        .card-hover {
            transition: all 0.3s ease;
        }
        .card-hover:hover {
            transform: translateY(-4px);
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
        }
        .feature-highlight {
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            color: white;
            position: relative;
            overflow: hidden;
        }
        .account-section {
            background: linear-gradient(135deg, #f8fafc 0%, #ffffff 100%);
            border: 1px solid #e2e8f0;
            position: relative;
        }
        .account-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #1e40af, #3b82f6, #1e40af);
            border-radius: 0.5rem 0.5rem 0 0;
        }
        .transaction-item {
            transition: all 0.3s ease;
        }
        .transaction-item:hover {
            background: linear-gradient(135deg, #f8fafc 0%, #e2e8f0 100%);
            transform: translateX(4px);
        }
        .animated-border {
            position: relative;
            overflow: hidden;
        }
        .animated-border::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(59, 130, 246, 0.4), transparent);
            transition: left 0.5s;
        }
        .animated-border:hover::before {
            left: 100%;
        }
        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.8; }
        }
        .pulse-animation {
            animation: pulse 2s infinite;
        }
        .floating-shapes {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            pointer-events: none;
        }
        .floating-shape {
            position: absolute;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 50%;
            animation: float 8s infinite ease-in-out;
        }
        @keyframes float {
            0%, 100% { transform: translateY(0px) rotate(0deg); }
            33% { transform: translateY(-10px) rotate(120deg); }
            66% { transform: translateY(5px) rotate(240deg); }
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
    <!-- Include Shared Navigation -->
    <jsp:include page="WEB-INF/includes/navbar.jsp" />

    <!-- Account Details Content -->
    <div class="min-h-screen bg-gradient-to-br from-slate-50 via-blue-50 to-indigo-50 py-12 px-4 sm:px-6 lg:px-8 pt-28">
        <div class="max-w-7xl mx-auto">
            <!-- Enhanced Breadcrumb Navigation -->
            <nav class="flex mb-8 glassmorphism rounded-lg p-4" aria-label="Breadcrumb">
                <ol class="inline-flex items-center space-x-1 md:space-x-3">
                    <li class="inline-flex items-center">
                        <a href="dashboard.jsp" class="inline-flex items-center text-sm font-medium text-gray-700 hover:text-bank-blue transition-colors duration-200">
                            <svg class="w-4 h-4 mr-2" fill="currentColor" viewBox="0 0 20 20">
                                <path d="M10.707 2.293a1 1 0 00-1.414 0l-7 7a1 1 0 001.414 1.414L4 10.414V17a1 1 0 001 1h2a1 1 0 001-1v-2a1 1 0 011-1h2a1 1 0 011 1v2a1 1 0 001 1h2a1 1 0 001-1v-6.586l.293.293a1 1 0 001.414-1.414l-7-7z"></path>
                            </svg>
                            Dashboard
                        </a>
                    </li>
                    <li>
                        <div class="flex items-center">
                            <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                            </svg>
                            <span class="ml-1 text-sm font-medium text-bank-blue md:ml-2">Account Details</span>
                        </div>
                    </li>
                </ol>
            </nav>

            <!-- Enhanced Page Header -->
            <div class="feature-highlight rounded-2xl shadow-2xl p-4 sm:p-6 lg:p-8 mb-6 lg:mb-8 relative overflow-hidden">
                <div class="floating-shapes">
                    <div class="floating-shape" style="width: 60px; height: 60px; top: 10%; left: 10%;"></div>
                    <div class="floating-shape" style="width: 40px; height: 40px; top: 20%; right: 20%; animation-delay: 2s;"></div>
                    <div class="floating-shape" style="width: 80px; height: 80px; bottom: 15%; left: 15%; animation-delay: 4s;"></div>
                </div>
                <div class="relative z-10">
                    <div class="flex flex-col lg:flex-row justify-between items-start lg:items-center">
                        <div class="mb-4 lg:mb-0">
                            <h1 class="text-2xl sm:text-3xl lg:text-4xl font-bold text-white mb-2">Account Details</h1>
                            <p class="text-blue-100 text-sm sm:text-base lg:text-lg">Complete overview of your UniBank account</p>
                        </div>
                        <div class="flex flex-wrap gap-2 sm:gap-3 w-full lg:w-auto">
                            <a href="profile.jsp" class="animated-border bg-white/20 backdrop-blur-sm hover:bg-white/30 text-white px-4 sm:px-6 py-2 sm:py-3 rounded-xl text-xs sm:text-sm font-medium transition-all duration-200 flex items-center shadow-lg">
                                <svg class="w-4 h-4 sm:w-5 sm:h-5 mr-1 sm:mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                                </svg>
                                View Profile
                            </a>
                            <a href="dashboard.jsp" class="animated-border bg-white/20 backdrop-blur-sm hover:bg-white/30 text-white px-4 sm:px-6 py-2 sm:py-3 rounded-xl text-xs sm:text-sm font-medium transition-all duration-200 flex items-center shadow-lg">
                                <svg class="w-4 h-4 sm:w-5 sm:h-5 mr-1 sm:mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
                                </svg>
                                Dashboard
                            </a>
                            <button class="animated-border bg-bank-gold/90 backdrop-blur-sm hover:bg-bank-gold text-white px-4 sm:px-6 py-2 sm:py-3 rounded-xl text-xs sm:text-sm font-medium transition-all duration-200 flex items-center shadow-lg">
                                <svg class="w-4 h-4 sm:w-5 sm:h-5 mr-1 sm:mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                                </svg>
                                Refresh
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Enhanced Account Balance Card -->
            <div class="balance-card rounded-2xl shadow-2xl p-4 sm:p-6 lg:p-8 mb-6 lg:mb-8 text-white relative">
                <div class="relative z-10">
                    <div class="grid grid-cols-1 lg:grid-cols-3 gap-4 sm:gap-6 lg:gap-8">
                        <div class="lg:col-span-2">
                            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between mb-4 sm:mb-6">
                                <h2 class="text-2xl sm:text-3xl font-bold mb-2 sm:mb-0">Account Balance</h2>
                                <div class="bg-white/20 backdrop-blur-sm rounded-full p-2 sm:p-3 w-fit">
                                    <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                                    </svg>
                                </div>
                            </div>
                            <div class="text-3xl sm:text-4xl lg:text-5xl font-bold mb-4 account-balance pulse-animation">LKR 0.00</div>
                            <p class="text-blue-200 text-base sm:text-lg mb-4 sm:mb-6">Available Balance</p>
                            <div class="flex flex-col sm:flex-row sm:flex-wrap sm:items-center gap-3 sm:gap-6">
                                <div class="flex items-center space-x-2">
                                    <div class="w-3 h-3 sm:w-4 sm:h-4 bg-green-400 rounded-full account-status-indicator"></div>
                                    <span class="text-xs sm:text-sm font-medium account-status-text">Active</span>
                                </div>
                                <div class="flex items-center text-green-300">
                                    <svg class="w-4 h-4 sm:w-5 sm:h-5 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                                    </svg>
                                    <span class="text-xs sm:text-sm font-medium">Account Verified</span>
                                </div>
                                <div class="text-xs sm:text-sm text-blue-200">Last Updated: <span class="last-updated">Loading...</span></div>
                            </div>
                        </div>
                        <div class="flex items-center justify-center mt-6 lg:mt-0">
                            <div class="text-center bg-white/10 backdrop-blur-sm rounded-xl p-4 sm:p-6 w-full">
                                <div class="text-blue-200 text-xs sm:text-sm mb-2">Account Number</div>
                                <div class="text-lg sm:text-xl lg:text-2xl font-mono font-bold account-number">****-****-****</div>
                                <div class="text-blue-200 text-xs sm:text-sm mt-3 sm:mt-4">Account Type</div>
                                <div class="text-white font-semibold text-sm sm:text-base">Savings Account</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Enhanced Account Information Grid -->
            <div class="grid grid-cols-1 xl:grid-cols-3 gap-6 lg:gap-8 mb-6 lg:mb-8">
                <!-- Account Information -->
                <div class="xl:col-span-2">
                    <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover h-full flex flex-col">
                        <h2 class="text-xl sm:text-2xl font-bold text-gray-900 mb-6 sm:mb-8 flex items-center">
                            <div class="bg-gradient-to-r from-bank-blue to-blue-600 p-2 sm:p-3 rounded-full mr-3 sm:mr-4">
                                <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                                </svg>
                            </div>
                            <span class="text-base sm:text-xl lg:text-2xl">Account Information</span>
                        </h2>
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-6 flex-1">
                            <div class="space-y-1">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Account Holder</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-semibold text-gray-900 account-holder text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Account Type</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-semibold text-gray-900 account-type text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Account Number</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-mono font-semibold text-gray-900 account-number-full text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">IBAN</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-mono font-semibold text-gray-900 account-iban text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Branch</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-semibold text-gray-900 account-branch text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Account Status</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-semibold text-gray-900 account-status text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Opening Date</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-semibold text-gray-900 account-opening-date text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Currency</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-semibold text-gray-900 text-sm sm:text-base">LKR (Sri Lankan Rupee)</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Account Statistics -->
                <div class="space-y-6 lg:space-y-8 h-full flex flex-col">
                    <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover flex-1">
                        <h2 class="text-lg sm:text-xl lg:text-2xl font-bold text-gray-900 mb-6 sm:mb-8 flex items-center">
                            <div class="bg-gradient-to-r from-green-600 to-green-700 p-2 sm:p-3 rounded-full mr-3 sm:mr-4">
                                <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
                                </svg>
                            </div>
                            <span class="text-sm sm:text-lg lg:text-xl">Statistics</span>
                        </h2>
                        <div class="grid grid-cols-2 gap-3 sm:gap-4 lg:gap-6 flex-1">
                            <div class="bg-gradient-to-r from-blue-50 to-blue-100 rounded-xl p-3 sm:p-4 text-center transition-all duration-300 hover:from-blue-100 hover:to-blue-200">
                                <p class="text-lg sm:text-xl lg:text-2xl font-bold text-blue-600">24</p>
                                <p class="text-xs sm:text-sm text-blue-800">Total Transactions</p>
                            </div>
                            <div class="bg-gradient-to-r from-green-50 to-green-100 rounded-xl p-3 sm:p-4 text-center transition-all duration-300 hover:from-green-100 hover:to-green-200">
                                <p class="text-lg sm:text-xl lg:text-2xl font-bold text-green-600">15</p>
                                <p class="text-xs sm:text-sm text-green-800">Money Received</p>
                            </div>
                            <div class="bg-gradient-to-r from-purple-50 to-purple-100 rounded-xl p-3 sm:p-4 text-center transition-all duration-300 hover:from-purple-100 hover:to-purple-200">
                                <p class="text-lg sm:text-xl lg:text-2xl font-bold text-purple-600">9</p>
                                <p class="text-xs sm:text-sm text-purple-800">Money Sent</p>
                            </div>
                            <div class="bg-gradient-to-r from-orange-50 to-orange-100 rounded-xl p-3 sm:p-4 text-center transition-all duration-300 hover:from-orange-100 hover:to-orange-200">
                                <p class="text-lg sm:text-xl lg:text-2xl font-bold text-orange-600">3</p>
                                <p class="text-xs sm:text-sm text-orange-800">Pending Transactions</p>
                            </div>
                        </div>
                    </div>

                    <!-- Account Security -->
                    <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover flex-1">
                        <h2 class="text-lg sm:text-xl lg:text-2xl font-bold text-gray-900 mb-6 sm:mb-8 flex items-center">
                            <div class="bg-gradient-to-r from-red-600 to-red-700 p-2 sm:p-3 rounded-full mr-3 sm:mr-4">
                                <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                                </svg>
                            </div>
                            <span class="text-sm sm:text-lg lg:text-xl">Security</span>
                        </h2>
                        <div class="space-y-3 sm:space-y-4 flex-1 flex flex-col justify-between">
                            <div class="flex items-center justify-between p-3 sm:p-4 bg-gradient-to-r from-green-50 to-green-100 rounded-xl border border-green-200 transition-all duration-300 hover:from-green-100 hover:to-green-200">
                                <div class="flex items-center">
                                    <div class="w-2 h-2 sm:w-3 sm:h-3 bg-green-500 rounded-full mr-3 sm:mr-4"></div>
                                    <span class="text-xs sm:text-sm lg:text-base font-medium text-green-900">2FA Enabled</span>
                                </div>
                                <svg class="w-4 h-4 sm:w-5 sm:h-5 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                                </svg>
                            </div>
                            <div class="flex items-center justify-between p-3 sm:p-4 bg-gradient-to-r from-green-50 to-green-100 rounded-xl border border-green-200 transition-all duration-300 hover:from-green-100 hover:to-green-200">
                                <div class="flex items-center">
                                    <div class="w-2 h-2 sm:w-3 sm:h-3 bg-green-500 rounded-full mr-3 sm:mr-4"></div>
                                    <span class="text-xs sm:text-sm lg:text-base font-medium text-green-900">SMS Alerts</span>
                                </div>
                                <svg class="w-4 h-4 sm:w-5 sm:h-5 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                                </svg>
                            </div>
                            <div class="flex items-center justify-between p-3 sm:p-4 bg-gradient-to-r from-green-50 to-green-100 rounded-xl border border-green-200 transition-all duration-300 hover:from-green-100 hover:to-green-200">
                                <div class="flex items-center">
                                    <div class="w-2 h-2 sm:w-3 sm:h-3 bg-green-500 rounded-full mr-3 sm:mr-4"></div>
                                    <span class="text-xs sm:text-sm lg:text-base font-medium text-green-900">Email Alerts</span>
                                </div>
                                <svg class="w-4 h-4 sm:w-5 sm:h-5 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                                </svg>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Additional Account Details Section -->
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 lg:gap-8 mb-6 lg:mb-8">
                <!-- Account Management -->
                <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover">
                    <h2 class="text-lg sm:text-xl lg:text-2xl font-bold text-gray-900 mb-6 sm:mb-8 flex items-center">
                        <div class="bg-gradient-to-r from-purple-600 to-purple-700 p-2 sm:p-3 rounded-full mr-3 sm:mr-4">
                            <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4"></path>
                            </svg>
                        </div>
                        <span class="text-sm sm:text-lg lg:text-xl">Account Management</span>
                    </h2>
                    <div class="space-y-4 sm:space-y-6">
                        <div class="flex justify-between py-3 border-b border-gray-100">
                            <span class="text-gray-600 text-sm sm:text-base">Date Opened</span>
                            <span class="font-medium text-gray-900 date-opened text-sm sm:text-base">Loading...</span>
                        </div>
                        <div class="flex justify-between py-3 border-b border-gray-100">
                            <span class="text-gray-600 text-sm sm:text-base">Username</span>
                            <span class="font-medium text-gray-900 account-username text-sm sm:text-base">Loading...</span>
                        </div>
                        <div class="flex justify-between py-3 border-b border-gray-100">
                            <span class="text-gray-600 text-sm sm:text-base">Approval Status</span>
                            <span class="font-medium text-gray-900 approval-status text-sm sm:text-base">Loading...</span>
                        </div>
                        <div class="flex justify-between py-3">
                            <span class="text-gray-600 text-sm sm:text-base">Last Updated</span>
                            <span class="font-medium text-gray-900 last-updated text-sm sm:text-base">Loading...</span>
                        </div>
                    </div>
                </div>

                <!-- Branch Information -->
                <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover">
                    <h2 class="text-lg sm:text-xl lg:text-2xl font-bold text-gray-900 mb-6 sm:mb-8 flex items-center">
                        <div class="bg-gradient-to-r from-indigo-600 to-indigo-700 p-2 sm:p-3 rounded-full mr-3 sm:mr-4">
                            <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4"></path>
                            </svg>
                        </div>
                        <span class="text-sm sm:text-lg lg:text-xl">Branch Information</span>
                    </h2>
                    <div class="space-y-4 sm:space-y-6">
                        <div class="flex justify-between py-3 border-b border-gray-100">
                            <span class="text-gray-600 text-sm sm:text-base">Branch Name</span>
                            <span class="font-medium text-gray-900 branch-name text-sm sm:text-base">Loading...</span>
                        </div>
                        <div class="flex justify-between py-3 border-b border-gray-100">
                            <span class="text-gray-600 text-sm sm:text-base">Branch Address</span>
                            <span class="font-medium text-gray-900 branch-address text-sm sm:text-base">Loading...</span>
                        </div>
                        <div class="flex justify-between py-3 border-b border-gray-100">
                            <span class="text-gray-600 text-sm sm:text-base">Branch City</span>
                            <span class="font-medium text-gray-900 branch-city text-sm sm:text-base">Loading...</span>
                        </div>
                        <div class="flex justify-between py-3 border-b border-gray-100">
                            <span class="text-gray-600 text-sm sm:text-base">Branch Code</span>
                            <span class="font-medium text-gray-900 branch-code text-sm sm:text-base">Loading...</span>
                        </div>
                        <div class="flex justify-between py-3">
                            <span class="text-gray-600 text-sm sm:text-base">SWIFT Code</span>
                            <span class="font-medium text-gray-900 swift-code text-sm sm:text-base">Loading...</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Recent Transactions -->
            <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover mb-6 lg:mb-8">
                <div class="flex flex-col sm:flex-row sm:justify-between sm:items-center mb-6 sm:mb-8">
                    <h2 class="text-lg sm:text-xl lg:text-2xl font-bold text-gray-900 mb-4 sm:mb-0 flex items-center">
                        <div class="bg-gradient-to-r from-purple-600 to-purple-700 p-2 sm:p-3 rounded-full mr-3 sm:mr-4">
                            <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                            </svg>
                        </div>
                        <span class="text-sm sm:text-lg lg:text-xl">Recent Transactions</span>
                    </h2>
                    <button class="animated-border bg-bank-blue hover:bg-blue-700 text-white px-4 sm:px-6 py-2 sm:py-3 rounded-xl text-xs sm:text-sm font-medium transition-all duration-200 w-full sm:w-auto">
                        View All Transactions
                    </button>
                </div>
                <div class="space-y-4 transactions-container">
                    <div class="flex items-center justify-center p-8 text-gray-500">
                        <div class="text-center">
                            <svg class="w-12 h-12 mx-auto text-gray-400 mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4"></path>
                            </svg>
                            <p class="text-sm sm:text-base">No transactions available</p>
                            <p class="text-xs sm:text-sm text-gray-400 mt-2">Your recent transactions will appear here</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Financial Statistics -->
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6 lg:gap-8 mb-6 lg:mb-8">
                <!-- Monthly Income -->
                <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover">
                    <div class="flex items-center justify-between">
                        <div class="flex-1">
                            <p class="text-xs sm:text-sm lg:text-base text-gray-600 mb-2">Monthly Income</p>
                            <p class="text-lg sm:text-xl lg:text-2xl font-bold text-green-600 monthly-income">LKR 0.00</p>
                        </div>
                        <div class="bg-gradient-to-r from-green-100 to-green-200 p-3 sm:p-4 rounded-full ml-4">
                            <svg class="w-5 h-5 sm:w-6 sm:h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 11l5-5m0 0l5 5m-5-5v12"></path>
                            </svg>
                        </div>
                    </div>
                </div>

                <!-- Monthly Expenses -->
                <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover">
                    <div class="flex items-center justify-between">
                        <div class="flex-1">
                            <p class="text-xs sm:text-sm lg:text-base text-gray-600 mb-2">Monthly Expenses</p>
                            <p class="text-lg sm:text-xl lg:text-2xl font-bold text-red-600 monthly-expenses">LKR 0.00</p>
                        </div>
                        <div class="bg-gradient-to-r from-red-100 to-red-200 p-3 sm:p-4 rounded-full ml-4">
                            <svg class="w-5 h-5 sm:w-6 sm:h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 13l-5 5m0 0l-5-5m5 5V6"></path>
                            </svg>
                        </div>
                    </div>
                </div>

                <!-- Savings Goal -->
                <div class="account-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover sm:col-span-2 lg:col-span-1">
                    <div class="flex items-center justify-between">
                        <div class="flex-1">
                            <p class="text-xs sm:text-sm lg:text-base text-gray-600 mb-2">Savings Goal</p>
                            <p class="text-lg sm:text-xl lg:text-2xl font-bold text-bank-blue savings-goal">60%</p>
                        </div>
                        <div class="bg-gradient-to-r from-blue-100 to-blue-200 p-3 sm:p-4 rounded-full ml-4">
                            <svg class="w-5 h-5 sm:w-6 sm:h-6 text-bank-blue" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 7h8m0 0v8m0-8l-8 8-4-4-6 6"></path>
                            </svg>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Floating Action Button -->
    <div class="fixed bottom-6 right-6 z-50">
        <div class="relative">
            <button id="fab-toggle" class="bg-bank-blue hover:bg-blue-700 text-white p-4 rounded-full shadow-lg transition-all duration-300 transform hover:scale-110">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path>
                </svg>
            </button>
            <div id="fab-menu" class="absolute bottom-16 right-0 hidden">
                <div class="bg-white rounded-lg shadow-lg p-2 space-y-2">
                    <a href="dashboard.jsp" class="flex items-center text-gray-700 hover:text-bank-blue p-2 rounded-lg hover:bg-gray-100 transition-colors duration-200">
                        <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
                        </svg>
                        Dashboard
                    </a>
                    <a href="profile.jsp" class="flex items-center text-gray-700 hover:text-bank-blue p-2 rounded-lg hover:bg-gray-100 transition-colors duration-200">
                        <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                        </svg>
                        Profile
                    </a>
                </div>
            </div>
        </div>
    </div>

    <script>
        let accountDetailsCache = null;
        
        async function loadAccountDetails() {
            try {
                const response = await fetch('AccountDetailsData', {
                    method: 'GET',
                    headers: {
                        'Content-Type': 'application/json',
                    }
                });
                
                if (!response.ok) {
                    throw new Error(`HTTP error! status: ${response.status}`);
                }
                
                const data = await response.json();
                
                if (data.success) {
                    accountDetailsCache = data.data;
                    updateAccountDetailsDisplay(data.data);
                } else {
                    console.error('Account details fetch failed:', data.message);
                    showErrorToast('Failed to load account details');
                }
            } catch (error) {
                console.error('Error loading account details:', error);
                showErrorToast('Error loading account details');
            }
        }
        
        function updateAccountDetailsDisplay(data) {
            if (!data) return;
            
            if (data.account) {
                const balance = data.account.balance || 0;
                const formattedBalance = new Intl.NumberFormat('en-LK', {
                    style: 'currency',
                    currency: 'LKR',
                    minimumFractionDigits: 2
                }).format(balance);
                
                updateElement('.account-balance', formattedBalance);
                updateElement('.account-number', data.account.accountNumber || '****-****-****');
                updateElement('.account-number-full', data.account.accountNumber || '****-****-****');
                updateElement('.account-iban', data.account.iban || 'LK**UBKL****');
                updateElement('.account-type', data.account.accountType || 'Savings');
                updateElement('.account-status', data.account.status || 'Active');
                updateElement('.account-holder', data.account.holderName || 'N/A');
                updateElement('.account-branch', data.account.branch || 'Colombo Main');
                updateElement('.date-opened', data.account.dateOpened || 'N/A');
                updateElement('.account-username', data.account.username || 'N/A');
                updateElement('.approval-status', data.account.approvedStatus ? 'Approved' : 'Pending');
                
                updateAccountStatusIndicator(data.account.status);
            }
            
            if (data.account) {
                updateElement('.branch-name', data.account.branch || 'Colombo Main');
                updateElement('.branch-address', data.account.branchAddress || 'N/A');
                updateElement('.branch-city', data.account.branchCity || 'N/A');
                updateElement('.branch-code', data.account.branchCode || 'N/A');
                updateElement('.swift-code', data.account.swiftCode || 'UBKLKA22');
            }
            
            if (data.analytics) {
                const monthlyIncome = new Intl.NumberFormat('en-LK', {
                    style: 'currency',
                    currency: 'LKR',
                    minimumFractionDigits: 2
                }).format(data.analytics.monthlyIncome || 0);
                
                const monthlyExpenses = new Intl.NumberFormat('en-LK', {
                    style: 'currency',
                    currency: 'LKR',
                    minimumFractionDigits: 2
                }).format(data.analytics.monthlyExpenses || 0);
                
                updateElement('.monthly-income', monthlyIncome);
                updateElement('.monthly-expenses', monthlyExpenses);
                updateElement('.savings-goal', (data.analytics.savingsGoalPercentage || 0) + '%');
            }
            
            updateTransactionsDisplay(data.recentTransactions || []);
            
            updateElement('.last-updated', new Date().toLocaleString());
        }
        
        function updateAccountStatusIndicator(status) {
            const indicator = document.querySelector('.account-status-indicator');
            const statusText = document.querySelector('.account-status-text');
            
            if (indicator && statusText) {
                indicator.className = 'w-3 h-3 rounded-full';
                
                switch (status?.toLowerCase()) {
                    case 'active':
                        indicator.classList.add('bg-green-400');
                        statusText.textContent = 'Active';
                        break;
                    case 'inactive':
                        indicator.classList.add('bg-red-400');
                        statusText.textContent = 'Inactive';
                        break;
                    case 'pending':
                        indicator.classList.add('bg-yellow-400');
                        statusText.textContent = 'Pending';
                        break;
                    default:
                        indicator.classList.add('bg-gray-400');
                        statusText.textContent = 'Unknown';
                }
            }
        }
        
        function updateTransactionsDisplay(transactions) {
            const container = document.querySelector('.transactions-container');
            if (!container) return;
            
            if (!transactions || transactions.length === 0) {
                container.innerHTML = `
                    <div class="flex items-center justify-center p-8 sm:p-12 text-gray-500">
                        <div class="text-center max-w-md">
                            <div class="bg-gradient-to-r from-gray-100 to-gray-200 p-4 sm:p-6 rounded-full inline-block mb-4">
                                <svg class="w-12 h-12 sm:w-16 sm:h-16 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4"></path>
                                </svg>
                            </div>
                            <h3 class="text-lg sm:text-xl font-semibold text-gray-700 mb-2">No Recent Transactions</h3>
                            <p class="text-sm sm:text-base text-gray-500 mb-1">Your account doesn't have any recent transactions</p>
                            <p class="text-xs sm:text-sm text-gray-400">When you make transactions, they will appear here</p>
                        </div>
                    </div>
                `;
                return;
            }
            
            container.innerHTML = '';
            
            transactions.slice(0, 5).forEach(transaction => {
                const transactionElement = createTransactionElement(transaction);
                container.appendChild(transactionElement);
            });
        }
        
        function createTransactionElement(transaction) {
            const div = document.createElement('div');
            div.className = 'flex items-center justify-between p-4 hover:bg-gray-50 rounded-lg transition-colors border-b border-gray-100';
            
            const isCredit = transaction.type === 'credit';
            const iconColor = isCredit ? 'text-green-600' : 'text-red-600';
            const bgColor = isCredit ? 'bg-green-100' : 'bg-red-100';
            const amountColor = isCredit ? 'text-green-600' : 'text-red-600';
            const amountPrefix = isCredit ? '+ ' : '- ';
            
            const formattedAmount = new Intl.NumberFormat('en-LK', {
                style: 'currency',
                currency: 'LKR',
                minimumFractionDigits: 2
            }).format(transaction.amount);
            
            div.innerHTML = `
                <div class="flex items-center space-x-4">
                    <div class="${bgColor} p-3 rounded-full">
                        <svg class="w-6 h-6 ${iconColor}" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            ${isCredit ? 
                                '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 11l5-5m0 0l5 5m-5-5v12"></path>' :
                                '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 13l-5 5m0 0l-5-5m5 5V6"></path>'
                            }
                        </svg>
                    </div>
                    <div>
                        <p class="text-sm font-medium text-gray-900">${transaction.description}</p>
                        <p class="text-xs text-gray-500">${transaction.date}</p>
                    </div>
                </div>
                <div class="text-right">
                    <p class="text-sm font-semibold ${amountColor}">${amountPrefix}${formattedAmount}</p>
                </div>
            `;
            
            return div;
        }
        
        function updateElement(selector, value) {
            const elements = document.querySelectorAll(selector);
            elements.forEach(element => {
                element.textContent = value;
            });
        }
        
        function handleLogoutWithConfirmation() {
            if (confirm('Are you sure you want to logout?')) {
                fetch('logout', {
                    method: 'POST',
                    headers: {
                        'X-Requested-With': 'XMLHttpRequest'
                    }
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        window.location.href = data.redirectUrl || 'login.jsp';
                    } else {
                        alert('Logout failed. Please try again.');
                    }
                })
                .catch(error => {
                    console.error('Logout error:', error);
                    alert('An error occurred during logout. Please try again.');
                });
            }
        }
        
        function initializeMobileMenu() {
            const mobileMenuButton = document.getElementById('mobile-menu-button');
            const mobileMenu = document.getElementById('mobile-menu');
            const hamburger = document.getElementById('hamburger');
            const close = document.getElementById('close');
            
            if (mobileMenuButton && mobileMenu) {
                mobileMenuButton.addEventListener('click', function() {
                    mobileMenu.classList.toggle('hidden');
                    hamburger.classList.toggle('hidden');
                    close.classList.toggle('hidden');
                });
            }
        }
        
        function initializeFAB() {
            const fabToggle = document.getElementById('fab-toggle');
            const fabMenu = document.getElementById('fab-menu');
            
            if (fabToggle && fabMenu) {
                fabToggle.addEventListener('click', function(e) {
                    e.preventDefault();
                    fabMenu.classList.toggle('hidden');
                });
                
                document.addEventListener('click', function(e) {
                    if (!fabToggle.contains(e.target) && !fabMenu.contains(e.target)) {
                        fabMenu.classList.add('hidden');
                    }
                });
            }
        }
        
        document.addEventListener('DOMContentLoaded', function() {
            document.body.classList.add('loaded');
            initializeMobileMenu();
            initializeFAB();
            loadAccountDetails();
        });
    </script>

    <!-- Professional Footer -->
    <jsp:include page="WEB-INF/includes/footer.jsp" />

</body>
</html>
