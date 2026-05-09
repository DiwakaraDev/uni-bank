<%--
  UniBank Landing Page
  Created by IntelliJ IDEA.
  User: PaTHuM
  Date: 7/5/2025
  Time: 5:26 PM
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UniBank - Your Trusted Banking Partner</title>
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
<body class="bg-gray-50">
    <!-- Include Shared Navigation -->
    <jsp:include page="WEB-INF/includes/navbar.jsp" />

    <!-- Hero Section -->
    <section class="bg-gradient-to-r from-bank-blue to-bank-light-blue text-white py-20 pt-36">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center">
                <h1 class="text-4xl md:text-6xl font-bold mb-6">
                    Your Financial Partner in Sri Lanka
                </h1>
                <p class="text-xl md:text-2xl mb-8 text-blue-100">
                    Experience modern banking with UniBank - trusted by Sri Lankans nationwide
                </p>
                <div class="flex justify-center space-x-4">
                    <a href="register.jsp" class="bg-bank-gold hover:bg-yellow-500 text-white px-8 py-3 rounded-lg text-lg font-medium">
                        Open Account
                    </a>
                    <button class="bg-transparent border-2 border-white hover:bg-white hover:text-bank-blue text-white px-8 py-3 rounded-lg text-lg font-medium">
                        Learn More
                    </button>
                </div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section id="about" class="py-20 bg-white">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center mb-16">
                <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-4">Why Choose UniBank?</h2>
                <p class="text-lg text-gray-600 max-w-2xl mx-auto">
                    We offer comprehensive banking solutions designed to meet your financial needs
                </p>
            </div>
            
            <div class="grid md:grid-cols-3 gap-8">
                <div class="text-center p-6 rounded-lg border border-gray-200 hover:shadow-lg">
                    <div class="w-16 h-16 bg-bank-blue rounded-full flex items-center justify-center mx-auto mb-4">
                        <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                        </svg>
                    </div>
                    <h3 class="text-xl font-semibold text-gray-900 mb-2">Secure Banking</h3>
                    <p class="text-gray-600">Advanced security measures to protect your money and personal information</p>
                </div>
                
                <div class="text-center p-6 rounded-lg border border-gray-200 hover:shadow-lg">
                    <div class="w-16 h-16 bg-bank-blue rounded-full flex items-center justify-center mx-auto mb-4">
                        <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1"></path>
                        </svg>
                    </div>
                    <h3 class="text-xl font-semibold text-gray-900 mb-2">24/7 Access</h3>
                    <p class="text-gray-600">Access your account anytime, anywhere with our online and mobile banking</p>
                </div>
                
                <div class="text-center p-6 rounded-lg border border-gray-200 hover:shadow-lg">
                    <div class="w-16 h-16 bg-bank-blue rounded-full flex items-center justify-center mx-auto mb-4">
                        <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path>
                        </svg>
                    </div>
                    <h3 class="text-xl font-semibold text-gray-900 mb-2">Expert Support</h3>
                    <p class="text-gray-600">Dedicated customer support team ready to help you with all your banking needs</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Services Section -->
    <section id="services" class="py-20 bg-gray-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center mb-16">
                <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-4">Our Services</h2>
                <p class="text-lg text-gray-600 max-w-2xl mx-auto">
                    Complete banking solutions for individuals and businesses
                </p>
            </div>
            
            <div class="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
                <div class="bg-white p-6 rounded-lg shadow-md hover:shadow-lg">
                    <h3 class="text-lg font-semibold text-gray-900 mb-2">Savings Account</h3>
                    <p class="text-gray-600 text-sm">Earn competitive interest rates on your savings</p>
                </div>
                
                <div class="bg-white p-6 rounded-lg shadow-md hover:shadow-lg">
                    <h3 class="text-lg font-semibold text-gray-900 mb-2">Current Account</h3>
                    <p class="text-gray-600 text-sm">Flexible account for your daily transactions</p>
                </div>
                
                <div class="bg-white p-6 rounded-lg shadow-md hover:shadow-lg">
                    <h3 class="text-lg font-semibold text-gray-900 mb-2">Loans</h3>
                    <p class="text-gray-600 text-sm">Personal and business loans with competitive rates</p>
                </div>
                
                <div class="bg-white p-6 rounded-lg shadow-md hover:shadow-lg">
                    <h3 class="text-lg font-semibold text-gray-900 mb-2">Investment</h3>
                    <p class="text-gray-600 text-sm">Grow your wealth with our investment products</p>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="py-20 bg-bank-blue text-white">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
            <h2 class="text-3xl md:text-4xl font-bold mb-4">Ready to Get Started?</h2>
            <p class="text-xl text-blue-100 mb-8">Join thousands of satisfied customers across Sri Lanka who trust UniBank</p>
            <a href="register.jsp" class="bg-bank-gold hover:bg-yellow-500 text-white px-8 py-3 rounded-lg text-lg font-medium">
                Open Your Account Today
            </a>
        </div>
    </section>

    <script>
        window.addEventListener('load', function() {
            document.body.classList.add('loaded');
        });

        const mobileMenuButton = document.getElementById('mobile-menu-button');
        const mobileMenu = document.getElementById('mobile-menu');
        const hamburgerIcon = document.getElementById('hamburger');
        const closeIcon = document.getElementById('close');

        mobileMenuButton.addEventListener('click', function() {
            mobileMenu.classList.toggle('hidden');
            
            hamburgerIcon.classList.toggle('hidden');
            closeIcon.classList.toggle('hidden');
        });

        const mobileMenuLinks = mobileMenu.querySelectorAll('a');
        mobileMenuLinks.forEach(link => {
            link.addEventListener('click', function() {
                mobileMenu.classList.add('hidden');
                hamburgerIcon.classList.remove('hidden');
                closeIcon.classList.add('hidden');
            });
        });

        document.addEventListener('click', function(event) {
            const isClickInsideMenu = mobileMenu.contains(event.target);
            const isClickOnButton = mobileMenuButton.contains(event.target);
            
            if (!isClickInsideMenu && !isClickOnButton && !mobileMenu.classList.contains('hidden')) {
                mobileMenu.classList.add('hidden');
                hamburgerIcon.classList.remove('hidden');
                closeIcon.classList.add('hidden');
            }
        });

        window.addEventListener('resize', function() {
            if (window.innerWidth >= 768) { // md breakpoint
                mobileMenu.classList.add('hidden');
                hamburgerIcon.classList.remove('hidden');
                closeIcon.classList.add('hidden');
            }
        });

        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const target = document.querySelector(this.getAttribute('href'));
                if (target) {
                    const navHeight = document.querySelector('nav').offsetHeight;
                    const targetPosition = target.offsetTop - navHeight;
                    window.scrollTo({
                        top: targetPosition,
                        behavior: 'smooth'
                    });
                }
            });
        });
    </script>

    <!-- Professional Footer -->
    <jsp:include page="WEB-INF/includes/footer.jsp" />

</body>
</html>
