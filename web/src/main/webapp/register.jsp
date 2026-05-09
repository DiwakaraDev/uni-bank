<%--
  Customer Registration Page
  UniBank Registration Form
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - UniBank</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <!-- Glass Navbar CSS -->
    <link rel="stylesheet" href="assets/css/glass-navbar.css">
    <!-- Toastify CSS -->
    <link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/toastify-js/src/toastify.min.css">
    <!-- Toastify JS -->
    <script type="text/javascript" src="https://cdn.jsdelivr.net/npm/toastify-js"></script>
    <!-- Toast Utilities -->
<script src="assets/js/toast-utils.js"></script>
    <script src="assets/js/userRegistration.js" defer></script>
    <style>
        body {
            opacity: 0;
            transition: opacity 0.5s ease-in-out;
        }
        body.loaded {
            opacity: 1;
        }

        /* Multi-step form transitions */
        .form-step {
            transition: all 0.3s ease-in-out;
        }

        .form-step.slide-out-left {
            transform: translateX(-100%);
            opacity: 0;
        }

        .form-step.slide-out-right {
            transform: translateX(100%);
            opacity: 0;
        }

        .form-step.slide-in-left {
            transform: translateX(-100%);
            opacity: 0;
        }

        .form-step.slide-in-right {
            transform: translateX(100%);
            opacity: 0;
        }

        .form-step.active {
            transform: translateX(0);
            opacity: 1;
        }

        /* Progress indicator styles */
        .step-indicator.completed {
            background-color: #10b981 !important;
            color: white !important;
        }

        .step-indicator.active {
            background-color: #1e40af !important;
            color: white !important;
        }

        .step-label.completed {
            color: #10b981 !important;
        }

        .step-label.active {
            color: #1e40af !important;
        }

        .progress-line.completed {
            background-color: #10b981 !important;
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

    <!-- Registration Form -->
    <div class="py-12 pt-28">
        <div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="bg-white shadow-xl rounded-lg overflow-hidden">
                <div class="bg-gradient-to-r from-bank-blue to-bank-light-blue px-6 py-8">
                    <h1 class="text-3xl font-bold text-white text-center">Open Your Account</h1>
                    <p class="text-center text-blue-100 mt-2">Join UniBank and start your financial journey</p>
                </div>

                <form class="px-8 py-8 space-y-6" action="CustomerCreateAccount" method="POST">
                    <!-- Progress Indicator -->
                    <div class="mb-8">
                        <div class="flex items-center justify-center space-x-2 md:space-x-4" id="progressIndicator">
                            <div class="flex items-center">
                                <div class="w-8 h-8 bg-bank-blue text-white rounded-full flex items-center justify-center text-sm font-medium step-indicator" data-step="1">1</div>
                                <span class="ml-2 text-sm font-medium text-bank-blue step-label">Personal Info</span>
                            </div>
                            <div class="w-8 md:w-16 h-1 bg-gray-200 progress-line" data-line="1"></div>
                            <div class="flex items-center">
                                <div class="w-8 h-8 bg-gray-200 text-gray-500 rounded-full flex items-center justify-center text-sm font-medium step-indicator" data-step="2">2</div>
                                <span class="ml-2 text-sm font-medium text-gray-500 step-label">Address Info</span>
                            </div>
                            <div class="w-8 md:w-16 h-1 bg-gray-200 progress-line" data-line="2"></div>
                            <div class="flex items-center">
                                <div class="w-8 h-8 bg-gray-200 text-gray-500 rounded-full flex items-center justify-center text-sm font-medium step-indicator" data-step="3">3</div>
                                <span class="ml-2 text-sm font-medium text-gray-500 step-label">Account Info</span>
                            </div>
                            <div class="w-8 md:w-16 h-1 bg-gray-200 progress-line" data-line="3"></div>
                            <div class="flex items-center">
                                <div class="w-8 h-8 bg-gray-200 text-gray-500 rounded-full flex items-center justify-center text-sm font-medium step-indicator" data-step="4">4</div>
                                <span class="ml-2 text-sm font-medium text-gray-500 step-label">Security Info</span>
                            </div>
                        </div>
                    </div>

                    <!-- Personal Information Section -->
                    <div class="form-step" id="step1" style="display: block;">
                        <div class="border-b border-gray-200 pb-6">
                            <h2 class="text-xl font-semibold text-gray-900 mb-4">Personal Information</h2>

                            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                                <div>
                                    <label for="firstName" class="block text-sm font-medium text-gray-700 mb-1">First Name *</label>
                                    <input type="text" id="firstName" name="firstName" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>

                                <div>
                                    <label for="lastName" class="block text-sm font-medium text-gray-700 mb-1">Last Name *</label>
                                    <input type="text" id="lastName" name="lastName" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>

                                <div>
                                    <label for="email" class="block text-sm font-medium text-gray-700 mb-1">Email Address *</label>
                                    <input type="email" id="email" name="email" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>

                                <div>
                                    <label for="phone" class="block text-sm font-medium text-gray-700 mb-1">Mobile Number *</label>
                                    <input type="tel" id="phone" name="phone" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent"
                                           placeholder="07XXXXXXXX">
                                </div>

                                <div>
                                    <label for="dateOfBirth" class="block text-sm font-medium text-gray-700 mb-1">Date of Birth *</label>
                                    <input type="date" id="dateOfBirth" name="dateOfBirth" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>

                                <div>
                                    <label for="nationalId" class="block text-sm font-medium text-gray-700 mb-1">National Identity Card (NIC) *</label>
                                    <input type="text" id="nationalId" name="nationalId" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent"
                                           placeholder="e.g., 123456789V or 20001234567">
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Address Information Section -->
                    <div class="form-step" id="step2" style="display: none;">
                        <div class="border-b border-gray-200 pb-6">
                            <h2 class="text-xl font-semibold text-gray-900 mb-4">Address Information</h2>

                            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                                <div class="md:col-span-2">
                                    <label for="addressLine1" class="block text-sm font-medium text-gray-700 mb-1">Address Line 1 *</label>
                                    <input type="text" id="addressLine1" name="addressLine1" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent"
                                           placeholder="House number, street name">
                                </div>

                                <div class="md:col-span-2">
                                    <label for="addressLine2" class="block text-sm font-medium text-gray-700 mb-1">Address Line 2</label>
                                    <input type="text" id="addressLine2" name="addressLine2"
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent"
                                           placeholder="Apartment, suite, building (optional)">
                                </div>

                                <div>
                                    <label for="zipCode" class="block text-sm font-medium text-gray-700 mb-1">Postal Code *</label>
                                    <input type="text" id="zipCode" name="zipCode" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent"
                                           placeholder="e.g., 10100">
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Account Information Section -->
                    <div class="form-step" id="step3" style="display: none;">
                        <div class="border-b border-gray-200 pb-6">
                            <h2 class="text-xl font-semibold text-gray-900 mb-4">Account Information</h2>

                            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                                <div>
                                    <label for="accountType" class="block text-sm font-medium text-gray-700 mb-1">Account Type *</label>
                                    <select id="accountType" name="accountType" required
                                            class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                        <option value="">Select Account Type</option>
                                        <option value="savings">Savings Account</option>
                                        <option value="current">Current Account</option>
                                        <option value="student">Student Account</option>
                                        <option value="senior">Senior Citizen Account</option>
                                    </select>
                                </div>

                                <div>
                                    <label for="initialDeposit" class="block text-sm font-medium text-gray-700 mb-1">Initial Deposit Amount *</label>
                                    <input type="number" id="initialDeposit" name="initialDeposit" min="1000" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent"
                                           placeholder="Minimum LKR 1,000">
                                </div>

                                <div>
                                    <label for="branchSelect" class="block text-sm font-medium text-gray-700 mb-1">
                                        Select Branch *
                                        <button type="button" onclick="loadBranches()"
                                                class="ml-2 text-bank-blue hover:underline text-xs"
                                                title="Refresh branch list">
                                            🔄 Refresh
                                        </button>
                                    </label>
                                    <select id="branchSelect" name="branchSelect" required
                                            class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                        <option value="">Loading branches...</option>
                                    </select>
                                    <div id="branchError" class="text-red-500 text-sm mt-1" style="display: none;"></div>
                                </div>

                                <div>
                                    <label for="occupation" class="block text-sm font-medium text-gray-700 mb-1">Occupation *</label>
                                    <input type="text" id="occupation" name="occupation" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>

                                <div>
                                    <label for="monthlyIncome" class="block text-sm font-medium text-gray-700 mb-1">Monthly Income *</label>
                                    <select id="monthlyIncome" name="monthlyIncome" required
                                            class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                        <option value="">Select Income Range</option>
                                        <option value="under-25000">Under LKR 25,000</option>
                                        <option value="25000-50000">LKR 25,000 - 50,000</option>
                                        <option value="50000-100000">LKR 50,000 - 100,000</option>
                                        <option value="100000-200000">LKR 100,000 - 200,000</option>
                                        <option value="200000-500000">LKR 200,000 - 500,000</option>
                                        <option value="over-500000">Over LKR 500,000</option>
                                    </select>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Security Section -->
                    <div class="form-step" id="step4" style="display: none;">
                        <div class="border-b border-gray-200 pb-6">
                            <h2 class="text-xl font-semibold text-gray-900 mb-4">Security Information</h2>

                            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                                <div>
                                    <label for="username" class="block text-sm font-medium text-gray-700 mb-1">Username *</label>
                                    <input type="text" id="username" name="username" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>

                                <div>
                                    <label for="password" class="block text-sm font-medium text-gray-700 mb-1">Password *</label>
                                    <input type="password" id="password" name="password" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>

                                <div>
                                    <label for="confirmPassword" class="block text-sm font-medium text-gray-700 mb-1">Confirm Password *</label>
                                    <input type="password" id="confirmPassword" name="confirmPassword" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>

                                <div>
                                    <label for="securityQuestion" class="block text-sm font-medium text-gray-700 mb-1">Security Question *</label>
                                    <select id="securityQuestion" name="securityQuestion" required
                                            class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                        <option value="">Select Security Question</option>
                                        <option value="mother-maiden">What is your mother's maiden name?</option>
                                        <option value="first-pet">What was your first pet's name?</option>
                                        <option value="birth-city">What city were you born in?</option>
                                        <option value="favorite-teacher">What was your favorite teacher's name?</option>
                                    </select>
                                </div>

                                <div class="md:col-span-2">
                                    <label for="securityAnswer" class="block text-sm font-medium text-gray-700 mb-1">Security Answer *</label>
                                    <input type="text" id="securityAnswer" name="securityAnswer" required
                                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-bank-blue focus:border-transparent">
                                </div>
                            </div>
                        </div>

                        <!-- Terms and Conditions -->
                        <div class="space-y-4 mt-6">
                            <div class="flex items-start">
                                <div class="flex items-center h-5">
                                    <input id="terms" name="terms" type="checkbox" required
                                           class="focus:ring-bank-blue h-4 w-4 text-bank-blue border-gray-300 rounded">
                                </div>
                                <div class="ml-3 text-sm">
                                    <label for="terms" class="font-medium text-gray-700">
                                        I agree to the <a href="#" class="text-bank-blue hover:underline">Terms and Conditions</a> and <a href="#" class="text-bank-blue hover:underline">Privacy Policy</a> *
                                    </label>
                                </div>
                            </div>

                            <div class="flex items-start">
                                <div class="flex items-center h-5">
                                    <input id="marketing" name="marketing" type="checkbox"
                                           class="focus:ring-bank-blue h-4 w-4 text-bank-blue border-gray-300 rounded">
                                </div>
                                <div class="ml-3 text-sm">
                                    <label for="marketing" class="font-medium text-gray-700">
                                        I would like to receive marketing communications from UniBank
                                    </label>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Navigation Buttons -->
                    <div class="pt-6 flex justify-between">
                        <button type="button" id="prevBtn" onclick="changeStep(-1)"
                                class="bg-gray-300 hover:bg-gray-400 text-gray-700 font-medium py-3 px-6 rounded-lg focus:outline-none focus:ring-2 focus:ring-gray-400 focus:ring-offset-2 transition-colors duration-200"
                                style="display: none;">
                            Previous
                        </button>

                        <div class="flex-1"></div>

                        <button type="button" id="nextBtn" onclick="changeStep(1)"
                                class="bg-bank-blue hover:bg-blue-700 text-white font-medium py-3 px-6 rounded-lg focus:outline-none focus:ring-2 focus:ring-bank-blue focus:ring-offset-2 transition-colors duration-200">
                            Next
                        </button>

                        <button type="button" id="submitBtn" onclick="submitRegistration()"
                                class="bg-bank-blue hover:bg-blue-700 text-white font-medium py-3 px-6 rounded-lg focus:outline-none focus:ring-2 focus:ring-bank-blue focus:ring-offset-2 transition-colors duration-200"
                                style="display: none;">
                            Submit Application
                        </button>
                    </div>

                    <div class="text-center text-sm text-gray-600">
                        Already have an account? <a href="login.jsp" class="text-bank-blue hover:underline font-medium">Sign In</a>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script>
        // Full page fade-in animation on load
        window.addEventListener('load', function() {
            document.body.classList.add('loaded');
        });

        // Mobile menu toggle functionality
        const mobileMenuButton = document.getElementById('mobile-menu-button');
        const mobileMenu = document.getElementById('mobile-menu');
        const hamburgerIcon = document.getElementById('hamburger');
        const closeIcon = document.getElementById('close');

        mobileMenuButton.addEventListener('click', function() {
            // Toggle mobile menu visibility
            mobileMenu.classList.toggle('hidden');

            // Toggle icons
            hamburgerIcon.classList.toggle('hidden');
            closeIcon.classList.toggle('hidden');
        });

        // Close mobile menu when clicking on menu items
        const mobileMenuLinks = mobileMenu.querySelectorAll('a');
        mobileMenuLinks.forEach(link => {
            link.addEventListener('click', function() {
                mobileMenu.classList.add('hidden');
                hamburgerIcon.classList.remove('hidden');
                closeIcon.classList.add('hidden');
            });
        });

        // Close mobile menu when clicking outside
        document.addEventListener('click', function(event) {
            const isClickInsideMenu = mobileMenu.contains(event.target);
            const isClickOnButton = mobileMenuButton.contains(event.target);

            if (!isClickInsideMenu && !isClickOnButton && !mobileMenu.classList.contains('hidden')) {
                mobileMenu.classList.add('hidden');
                hamburgerIcon.classList.remove('hidden');
                closeIcon.classList.add('hidden');
            }
        });

        // Close mobile menu on window resize to desktop size
        window.addEventListener('resize', function() {
            if (window.innerWidth >= 768) { // md breakpoint
                mobileMenu.classList.add('hidden');
                hamburgerIcon.classList.remove('hidden');
                closeIcon.classList.add('hidden');
            }
        });
    </script>

    <!-- Professional Footer -->
    <jsp:include page="WEB-INF/includes/footer.jsp" />

</body>
</html>
