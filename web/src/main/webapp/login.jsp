<%--
  Customer Login Page
  UniBank Login Form
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - UniBank</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <!-- Glass Navbar CSS -->
    <link rel="stylesheet" href="assets/css/glass-navbar.css">
    <!-- Toastify CSS -->
    <link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/toastify-js/src/toastify.min.css">
    <!-- Toastify JS -->
    <script type="text/javascript" src="https://cdn.jsdelivr.net/npm/toastify-js"></script>
    <!-- Toast Utilities -->
    <script src="assets/js/toast-utils.js"></script>
    <!-- User Login JS -->
    <script src="assets/js/userLogin.js" defer></script>
    <style>
        body {
            opacity: 0;
            transition: opacity 0.5s ease-in-out;
        }
        body.loaded {
            opacity: 1;
        }

        /* Login form animations */
        .login-form {
            transition: all 0.3s ease-in-out;
        }

        .login-form.shake {
            animation: shake 0.5s;
        }

        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            25% { transform: translateX(-5px); }
            75% { transform: translateX(5px); }
        }

        /* Error field styling */
        .field-error {
            animation: slideDown 0.3s ease-out;
        }

        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* Loading button animation */
        .loading-btn {
            position: relative;
            overflow: hidden;
        }

        .loading-btn::after {
            content: '';
            position: absolute;
            top: 50%;
            left: 50%;
            width: 20px;
            height: 20px;
            margin: -10px 0 0 -10px;
            border: 2px solid transparent;
            border-top: 2px solid white;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            opacity: 0;
        }

        .loading-btn.loading::after {
            opacity: 1;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        /* Lockout message styling */
        .lockout-message {
            animation: slideIn 0.5s ease-out;
        }

        @keyframes slideIn {
            from {
                opacity: 0;
                transform: translateY(-20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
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

<!-- Login Content -->
<div class="flex items-center justify-center py-12 px-4 sm:px-6 lg:px-8 pt-28">
    <div class="max-w-md w-full space-y-8">
        <div class="bg-white shadow-xl rounded-lg p-8 login-form">
            <div class="text-center">
                <div class="flex items-center justify-center mb-6">
                    <div class="h-12 w-12 bg-bank-blue rounded-full flex items-center justify-center">
                        <span class="text-white font-bold text-xl">U</span>
                    </div>
                </div>
                <h2 class="text-3xl font-bold text-gray-900 mb-2">Welcome Back</h2>
                <p class="text-gray-600">Sign in to your UniBank account</p>
            </div>

            <!-- Login Form -->
            <form class="mt-8 space-y-6" id="loginForm" novalidate>
                <div class="space-y-4">
                    <div>
                        <label for="username" class="block text-sm font-medium text-gray-700 mb-1">
                            Username or Email *
                        </label>
                        <input type="text" id="username" name="username"
                               class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent transition-colors duration-200"
                               placeholder="Enter your username or email"
                               autocomplete="username">
                    </div>

                    <div>
                        <label for="password" class="block text-sm font-medium text-gray-700 mb-1">
                            Password *
                        </label>
                        <div class="relative">
                            <input type="password" id="password" name="password"
                                   class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent transition-colors duration-200"
                                   placeholder="Enter your password"
                                   autocomplete="current-password">
                            <button type="button" id="togglePassword"
                                    class="absolute inset-y-0 right-0 pr-3 flex items-center text-gray-400 hover:text-gray-600"
                                    onclick="togglePasswordVisibility()">
                                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"></path>
                                </svg>
                            </button>
                        </div>
                    </div>
                </div>

                <div class="flex items-center justify-between">
                    <div class="flex items-center">
                        <input id="remember" name="remember" type="checkbox"
                               class="h-4 w-4 text-bank-blue focus:ring-bank-blue border-gray-300 rounded">
                        <label for="remember" class="ml-2 block text-sm text-gray-700">
                            Remember me
                        </label>
                    </div>

                    <div class="text-sm">
                        <a href="forgot-password.jsp" class="font-medium text-bank-blue hover:underline">
                            Forgot your password?
                        </a>
                    </div>
                </div>

                <!-- Login Button -->
                <div>
                    <button type="submit" id="loginBtn"
                            class="w-full bg-bank-blue hover:bg-blue-700 text-white font-medium py-3 px-4 rounded-lg focus:outline-none focus:ring-2 focus:ring-bank-blue focus:ring-offset-2 transition-colors duration-200 loading-btn">
                        Sign In
                    </button>
                </div>

                <!-- Registration Link -->
                <div class="text-center">
                    <span class="text-gray-600">Don't have an account? </span>
                    <a href="register.jsp" class="font-medium text-bank-blue hover:underline">
                        Sign up now
                    </a>
                </div>
            </form>

            <!-- Security Notice -->
            <div class="mt-6 text-center">
                <p class="text-xs text-gray-500">
                    🔒 Your connection is secure and encrypted
                </p>
            </div>
        </div>

        <!-- Account Approval Notice -->
        <div class="bg-amber-50 border border-amber-200 rounded-lg p-4 text-sm shadow-sm">
            <div class="flex items-start">
                <div class="text-amber-500 mr-3">⚠️</div>
                <div>
                    <h3 class="text-amber-800 font-medium">Account Approval Required</h3>
                    <p class="text-amber-700 mt-1">
                        Only accounts approved by the administrator can log in.
                        New accounts require administrator approval before login access is granted.
                        If your account is pending approval, please contact our support team.
                    </p>
                </div>
            </div>
        </div>

        <!-- Additional Security Information -->
        <div class="bg-blue-50 border border-blue-200 rounded-lg p-4 text-sm shadow-sm">
            <div class="flex items-start">
                <div class="text-blue-500 mr-3">ℹ️</div>
                <div>
                    <h3 class="text-blue-800 font-medium">Security Notice</h3>
                    <p class="text-blue-700 mt-1">
                        For your security, you will be logged out after 15 minutes of inactivity.
                        After 3 failed login attempts, your account will be temporarily locked.
                    </p>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Password Visibility Toggle Function -->
<script>
    function togglePasswordVisibility() {
        const passwordField = document.getElementById('password');
        const toggleButton = document.getElementById('togglePassword');

        if (passwordField.type === 'password') {
            passwordField.type = 'text';
            toggleButton.innerHTML = `
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13.875 18.825A10.05 10.05 0 0112 19c-4.478 0-8.268-2.943-9.543-7a9.97 9.97 0 011.563-3.029m5.858.908a3 3 0 114.243 4.243M9.878 9.878l4.242 4.242M9.878 9.878L3 3m6.878 6.878L21 21"></path>
                </svg>
            `;
        } else {
            passwordField.type = 'password';
            toggleButton.innerHTML = `
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"></path>
                </svg>
            `;
        }
    }
</script>

<!-- Main Page Scripts -->
<script>
    // Full page fade-in animation on load (preserving AOS fade)
    window.addEventListener('load', function() {
        document.body.classList.add('loaded');
    });

    // Prevent default form validation and handle with JavaScript
    document.getElementById('loginForm').addEventListener('submit', function(e) {
        e.preventDefault();
        if (typeof submitLogin === 'function') {
            submitLogin();
        }
    });

    // Mobile menu toggle functionality
    const mobileMenuButton = document.getElementById('mobile-menu-button');
    const mobileMenu = document.getElementById('mobile-menu');
    const hamburgerIcon = document.getElementById('hamburger');
    const closeIcon = document.getElementById('close');

    if (mobileMenuButton && mobileMenu) {
        mobileMenuButton.addEventListener('click', function() {
            mobileMenu.classList.toggle('hidden');
            if (hamburgerIcon) hamburgerIcon.classList.toggle('hidden');
            if (closeIcon) closeIcon.classList.toggle('hidden');
        });

        const mobileMenuLinks = mobileMenu.querySelectorAll('a');
        mobileMenuLinks.forEach(link => {
            link.addEventListener('click', function() {
                mobileMenu.classList.add('hidden');
                if (hamburgerIcon) hamburgerIcon.classList.remove('hidden');
                if (closeIcon) closeIcon.classList.add('hidden');
            });
        });

        document.addEventListener('click', function(event) {
            const isClickInsideMenu = mobileMenu.contains(event.target);
            const isClickOnButton = mobileMenuButton.contains(event.target);

            if (!isClickInsideMenu && !isClickOnButton && !mobileMenu.classList.contains('hidden')) {
                mobileMenu.classList.add('hidden');
                if (hamburgerIcon) hamburgerIcon.classList.remove('hidden');
                if (closeIcon) closeIcon.classList.add('hidden');
            }
        });

        window.addEventListener('resize', function() {
            if (window.innerWidth >= 768) {
                mobileMenu.classList.add('hidden');
                if (hamburgerIcon) hamburgerIcon.classList.remove('hidden');
                if (closeIcon) closeIcon.classList.add('hidden');
            }
        });
    }

    // Enter key handler for login
    document.addEventListener('keydown', function(e) {
        if (e.key === 'Enter' && (e.target.id === 'username' || e.target.id === 'password')) {
            e.preventDefault();
            if (typeof submitLogin === 'function') {
                submitLogin();
            }
        }
    });
</script>

<!-- Professional Footer -->
<jsp:include page="WEB-INF/includes/footer.jsp" />

</body>
</html>
