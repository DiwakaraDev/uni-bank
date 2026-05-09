<%--
  User Profile Page
  UniBank Customer Profile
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
    <title>My Profile - UniBank</title>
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
        .profile-avatar {
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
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
        .gradient-text {
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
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
        .stats-card {
            background: linear-gradient(135deg, #f8fafc 0%, #e2e8f0 100%);
            border: 1px solid #e2e8f0;
        }
        .feature-highlight {
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            color: white;
            position: relative;
            overflow: hidden;
        }
        .feature-highlight::before {
            content: '';
            position: absolute;
            top: -2px;
            left: -2px;
            right: -2px;
            bottom: -2px;
            background: linear-gradient(135deg, #1e40af, #3b82f6, #1e40af);
            border-radius: inherit;
            z-index: -1;
        }
        @keyframes float {
            0%, 100% { transform: translateY(0px); }
            50% { transform: translateY(-10px); }
        }
        .float-animation {
            animation: float 6s ease-in-out infinite;
        }
        .profile-section {
            background: linear-gradient(135deg, #f8fafc 0%, #ffffff 100%);
            border: 1px solid #e2e8f0;
            position: relative;
        }
        .profile-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #1e40af, #3b82f6, #1e40af);
            border-radius: 0.5rem 0.5rem 0 0;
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

    <!-- Profile Content -->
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
                            <span class="ml-1 text-sm font-medium gradient-text md:ml-2">Profile</span>
                        </div>
                    </li>
                </ol>
            </nav>

            <!-- Enhanced Profile Header -->
            <div class="feature-highlight rounded-2xl shadow-2xl p-4 sm:p-6 lg:p-8 mb-6 lg:mb-8 relative overflow-hidden">
                <!-- Floating elements for visual appeal -->
                <div class="absolute top-4 right-4 w-12 h-12 sm:w-16 sm:h-16 bg-white/10 rounded-full float-animation"></div>
                <div class="absolute bottom-4 left-4 w-8 h-8 sm:w-12 sm:h-12 bg-white/10 rounded-full float-animation" style="animation-delay: -3s;"></div>
                
                <div class="flex flex-col lg:flex-row items-center justify-between mb-4 lg:mb-6">
                    <h1 class="text-2xl sm:text-3xl lg:text-4xl font-bold text-white mb-4 lg:mb-0 text-center lg:text-left">My Profile</h1>
                    <div class="flex flex-wrap justify-center lg:justify-end gap-2 sm:gap-3">
                        <a href="account-details.jsp" class="animated-border bg-white/20 backdrop-blur-sm hover:bg-white/30 text-white px-4 sm:px-6 py-2 sm:py-3 rounded-xl text-xs sm:text-sm font-medium transition-all duration-200 flex items-center shadow-lg">
                            <svg class="w-4 h-4 sm:w-5 sm:h-5 mr-1 sm:mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 10h18M7 15h1m4 0h1m-7 4h12a3 3 0 003-3V8a3 3 0 00-3-3H6a3 3 0 00-3 3v8a3 3 0 003 3z"></path>
                            </svg>
                            Account Details
                        </a>
                        <a href="dashboard.jsp" class="animated-border bg-white/20 backdrop-blur-sm hover:bg-white/30 text-white px-4 sm:px-6 py-2 sm:py-3 rounded-xl text-xs sm:text-sm font-medium transition-all duration-200 flex items-center shadow-lg">
                            <svg class="w-4 h-4 sm:w-5 sm:h-5 mr-1 sm:mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
                            </svg>
                            Dashboard
                        </a>
                        <button class="animated-border bg-bank-gold/90 backdrop-blur-sm hover:bg-bank-gold text-white px-4 sm:px-6 py-2 sm:py-3 rounded-xl text-xs sm:text-sm font-medium transition-all duration-200 flex items-center shadow-lg">
                            <svg class="w-4 h-4 sm:w-5 sm:h-5 mr-1 sm:mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"></path>
                            </svg>
                            Edit Profile
                        </button>
                    </div>
                </div>
                
                <div class="flex flex-col lg:flex-row items-center space-y-4 lg:space-y-0 lg:space-x-6 xl:space-x-8">
                    <!-- Enhanced Profile Avatar -->
                    <div class="relative flex-shrink-0">
                        <div class="profile-avatar w-24 h-24 sm:w-28 sm:h-28 lg:w-32 lg:h-32 rounded-full flex items-center justify-center text-white text-2xl sm:text-3xl lg:text-4xl font-bold shadow-2xl ring-4 ring-white/30">
                            <span class="user-initials">UB</span>
                        </div>
                        <div class="absolute -bottom-1 -right-1 sm:-bottom-2 sm:-right-2 bg-green-500 w-6 h-6 sm:w-8 sm:h-8 rounded-full flex items-center justify-center">
                            <svg class="w-3 h-3 sm:w-4 sm:h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                            </svg>
                        </div>
                    </div>
                    
                    <!-- Enhanced User Info -->
                    <div class="flex-1 text-center lg:text-left min-w-0">
                        <h2 class="text-xl sm:text-2xl lg:text-3xl font-bold text-white user-full-name mb-1 sm:mb-2 truncate">Loading...</h2>
                        <p class="text-blue-100 text-sm sm:text-base lg:text-lg user-email mb-2 sm:mb-3 truncate">Loading...</p>
                        <div class="flex flex-wrap justify-center lg:justify-start gap-2 sm:gap-3 lg:gap-4">
                            <div class="bg-white/20 backdrop-blur-sm rounded-lg px-3 py-1 sm:px-4 sm:py-2 min-w-0">
                                <p class="text-blue-100 text-xs sm:text-sm">Account ID</p>
                                <p class="text-white font-semibold text-xs sm:text-sm user-account-id truncate">Loading...</p>
                            </div>
                            <div class="bg-white/20 backdrop-blur-sm rounded-lg px-3 py-1 sm:px-4 sm:py-2">
                                <p class="text-blue-100 text-xs sm:text-sm">Member Since</p>
                                <p class="text-white font-semibold text-xs sm:text-sm">2024</p>
                            </div>
                            <div class="bg-white/20 backdrop-blur-sm rounded-lg px-3 py-1 sm:px-4 sm:py-2">
                                <p class="text-blue-100 text-xs sm:text-sm">Status</p>
                                <p class="text-green-300 font-semibold text-xs sm:text-sm">Active</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Enhanced Profile Details Grid -->
            <div class="grid grid-cols-1 lg:grid-cols-2 xl:grid-cols-3 gap-4 sm:gap-6 lg:gap-8">
                <!-- Personal Information -->
                <div class="lg:col-span-1 xl:col-span-2">
                    <div class="profile-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover h-full">
                        <h2 class="text-xl sm:text-2xl font-bold text-gray-900 mb-4 sm:mb-6 lg:mb-8 flex items-center">
                            <div class="bg-gradient-to-r from-bank-blue to-blue-600 p-2 sm:p-3 rounded-full mr-3 sm:mr-4 flex-shrink-0">
                                <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                                </svg>
                            </div>
                            <span class="text-base sm:text-xl lg:text-2xl">Personal Information</span>
                        </h2>
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-6">
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">First Name</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-first-name text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Last Name</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-last-name text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Email Address</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-email-detail text-sm sm:text-base break-all">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Mobile Number</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-mobile text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2 md:col-span-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Address</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-address text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">National ID</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-nic text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Date of Birth</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-dob text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Right Column - Additional Information & Stats -->
                <div class="lg:col-span-1 xl:col-span-1 space-y-4 sm:space-y-6 lg:space-y-8">
                    <!-- Additional Information -->
                    <div class="profile-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover">
                        <h2 class="text-xl sm:text-2xl font-bold text-gray-900 mb-4 sm:mb-6 lg:mb-8 flex items-center">
                            <div class="bg-gradient-to-r from-purple-600 to-purple-700 p-2 sm:p-3 rounded-full mr-3 sm:mr-4 flex-shrink-0">
                                <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                                </svg>
                            </div>
                            <span class="text-base sm:text-xl lg:text-2xl">Account Details</span>
                        </h2>
                        <div class="space-y-4 sm:space-y-6">
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Occupation</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-occupation text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Monthly Income</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-monthly-income text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Account Type</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-account-type text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Username</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-username text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                            <div class="space-y-1 sm:space-y-2">
                                <label class="text-xs sm:text-sm font-medium text-gray-500">Security Question</label>
                                <div class="p-2 sm:p-3 bg-gray-50 rounded-lg border border-gray-200">
                                    <span class="font-medium text-gray-900 user-security-question text-sm sm:text-base">Loading...</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Account Statistics -->
                    <div class="profile-section rounded-2xl shadow-xl p-4 sm:p-6 lg:p-8 card-hover">
                        <h2 class="text-xl sm:text-2xl font-bold text-gray-900 mb-4 sm:mb-6 lg:mb-8 flex items-center">
                            <div class="bg-gradient-to-r from-green-600 to-green-700 p-2 sm:p-3 rounded-full mr-3 sm:mr-4 flex-shrink-0">
                                <svg class="w-5 h-5 sm:w-6 sm:h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
                                </svg>
                            </div>
                            <span class="text-base sm:text-xl lg:text-2xl">Quick Stats</span>
                        </h2>
                        <div class="grid grid-cols-1 gap-3 sm:gap-4">
                            <div class="stats-card rounded-xl p-3 sm:p-4 text-center">
                                <p class="text-xl sm:text-2xl font-bold text-bank-blue">15</p>
                                <p class="text-xs sm:text-sm text-gray-600">Total Transactions</p>
                            </div>
                            <div class="stats-card rounded-xl p-3 sm:p-4 text-center">
                                <p class="text-xl sm:text-2xl font-bold text-green-600">5</p>
                                <p class="text-xs sm:text-sm text-gray-600">This Month</p>
                            </div>
                            <div class="stats-card rounded-xl p-3 sm:p-4 text-center">
                                <p class="text-xl sm:text-2xl font-bold text-purple-600">2</p>
                                <p class="text-xs sm:text-sm text-gray-600">Pending</p>
                            </div>
                            <div class="stats-card rounded-xl p-3 sm:p-4 text-center">
                                <p class="text-xl sm:text-2xl font-bold text-orange-600">8</p>
                                <p class="text-xs sm:text-sm text-gray-600">Completed</p>
                            </div>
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
                    <a href="account-details.jsp" class="flex items-center text-gray-700 hover:text-bank-blue p-2 rounded-lg hover:bg-gray-100 transition-colors duration-200">
                        <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 10h18M7 15h1m4 0h1m-7 4h12a3 3 0 003-3V8a3 3 0 00-3-3H6a3 3 0 00-3 3v8a3 3 0 003 3z"></path>
                        </svg>
                        Account Details
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- JavaScript for Profile Data Loading -->
    <script>
        // Profile data cache
        let profileDataCache = null;
        
        // Load profile data from server
        async function loadProfileData() {
            try {
                const response = await fetch('ProfileData', {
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
                    profileDataCache = data.data;
                    updateProfileDisplay(data.data);
                } else {
                    console.error('Profile data fetch failed:', data.message);
                    showErrorToast('Failed to load profile data');
                }
            } catch (error) {
                console.error('Error loading profile data:', error);
                showErrorToast('Error loading profile data');
            }
        }
        
        // Update profile display with data
        function updateProfileDisplay(data) {
            if (!data || !data.user) return;
            
            const user = data.user;
            
            // Update header information
            updateElement('.user-full-name', user.fullName || 'Unknown User');
            updateElement('.user-email', user.email || 'No email');
            updateElement('.user-account-id', data.account ? data.account.accountId : 'N/A');
            
            // Update user initials
            const initials = getUserInitials(user.fullName || user.firstName || 'User');
            updateElement('.user-initials', initials);
            
            // Update personal information
            updateElement('.user-first-name', user.firstName || 'N/A');
            updateElement('.user-last-name', user.lastName || 'N/A');
            updateElement('.user-email-detail', user.email || 'N/A');
            updateElement('.user-mobile', user.mobile || 'N/A');
            updateElement('.user-address', user.address || 'N/A');
            updateElement('.user-nic', user.nic || 'N/A');
            updateElement('.user-dob', user.dateOfBirth || 'N/A');
            
            // Update additional information
            updateElement('.user-occupation', user.occupation || 'N/A');
            updateElement('.user-monthly-income', user.monthlyIncome || 'N/A');
            updateElement('.user-account-type', user.accountType || 'N/A');
            updateElement('.user-username', user.userName || 'N/A');
            updateElement('.user-security-question', user.securityQuestion || 'N/A');
        }
        
        // Helper function to update elements
        function updateElement(selector, value) {
            const elements = document.querySelectorAll(selector);
            elements.forEach(element => {
                element.textContent = value;
            });
        }
        
        // Get user initials
        function getUserInitials(fullName) {
            if (!fullName) return 'U';
            
            const names = fullName.split(' ');
            if (names.length >= 2) {
                return names[0].charAt(0).toUpperCase() + names[1].charAt(0).toUpperCase();
            }
            return names[0].charAt(0).toUpperCase();
        }
        
        // Handle logout with confirmation
        function handleLogoutWithConfirmation() {
            if (confirm('Are you sure you want to logout?')) {
                // Make an AJAX call to the logout servlet
                fetch('logout', {
                    method: 'POST',
                    headers: {
                        'X-Requested-With': 'XMLHttpRequest'
                    }
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        // Redirect to login page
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
        
        // Mobile menu toggle functionality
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
        
        // Floating Action Button functionality
        function initializeFAB() {
            const fabToggle = document.getElementById('fab-toggle');
            const fabMenu = document.getElementById('fab-menu');
            
            if (fabToggle && fabMenu) {
                fabToggle.addEventListener('click', function(e) {
                    e.preventDefault();
                    fabMenu.classList.toggle('hidden');
                });
                
                // Close menu when clicking outside
                document.addEventListener('click', function(e) {
                    if (!fabToggle.contains(e.target) && !fabMenu.contains(e.target)) {
                        fabMenu.classList.add('hidden');
                    }
                });
            }
        }
        
        // Initialize page
        document.addEventListener('DOMContentLoaded', function() {
            document.body.classList.add('loaded');
            initializeMobileMenu();
            initializeFAB();
            loadProfileData();
        });
    </script>

    <!-- Professional Footer -->
    <jsp:include page="WEB-INF/includes/footer.jsp" />

</body>
</html>
