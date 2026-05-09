<%--
  Professional Navigation Bar Component
  UniBank - Modern Banking Navigation
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="lk.jiat.unibank.core.enums.UserRole" %>
<%
    // Get current page name for active state
    String currentPage = request.getRequestURI();
    currentPage = currentPage.substring(currentPage.lastIndexOf("/") + 1);

    // Get user session data with flexible type handling
    Object isLoggedInObj = session.getAttribute("isLoggedIn");
    boolean isLoggedIn = false;

    if (isLoggedInObj instanceof Boolean) {
        isLoggedIn = (Boolean) isLoggedInObj;
    } else if (isLoggedInObj instanceof String) {
        isLoggedIn = "true".equalsIgnoreCase((String) isLoggedInObj);
    }

    String username = (String) session.getAttribute("username");
    String userFullName = (String) session.getAttribute("userFullName");
    String userEmail = (String) session.getAttribute("userEmail");
    String accountIdStr = (String) session.getAttribute("accountId");
    String userIdStr = (String) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");
    String displayRole = userRole != null ? (userRole.equals("ADMIN") ? "Administrator" : "Regular User") : "User";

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

<!-- Modern Professional Navigation -->
<nav class="professional-navbar" role="navigation" aria-label="Main Navigation">
    <div class="nav-container">
        <div class="nav-content">
            <!-- Brand Section -->
            <div class="nav-brand">
                <a href="<%= isLoggedIn ? "dashboard.jsp" : "index.jsp" %>"
                   class="brand-link"
                   aria-label="UniBank Home">
                    <div class="brand-logo">
                        <div class="logo-icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 2L2 7v10c0 5.55 3.84 10 9 11 5.16-1 9-5.45 9-11V7l-10-5z"/>
                                <path d="M9 12l2 2 4-4"/>
                            </svg>
                        </div>
                        <span class="brand-text">UniBank</span>
                    </div>
                </a>
            </div>

            <% if (isLoggedIn) { %>
            <!-- Authenticated Navigation -->
            <div class="nav-menu">
                <div class="nav-links">
                    <a href="dashboard.jsp"
                       class="nav-item <%= "dashboard.jsp".equals(currentPage) ? "active" : "" %>"
                       aria-current="<%= "dashboard.jsp".equals(currentPage) ? "page" : "false" %>">
                            <span class="nav-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <rect x="3" y="3" width="18" height="18" rx="2" ry="2"/>
                                    <line x1="9" y1="9" x2="15" y2="9"/>
                                    <line x1="9" y1="15" x2="15" y2="15"/>
                                </svg>
                            </span>
                        <span class="nav-text">Dashboard</span>
                    </a>

                    <a href="account-details.jsp"
                       class="nav-item <%= "account-details.jsp".equals(currentPage) ? "active" : "" %>"
                       aria-current="<%= "account-details.jsp".equals(currentPage) ? "page" : "false" %>">
                            <span class="nav-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <rect x="1" y="4" width="22" height="16" rx="2" ry="2"/>
                                    <line x1="1" y1="10" x2="23" y2="10"/>
                                </svg>
                            </span>
                        <span class="nav-text">Account</span>
                    </a>

                    <a href="profile.jsp"
                       class="nav-item <%= "profile.jsp".equals(currentPage) ? "active" : "" %>"
                       aria-current="<%= "profile.jsp".equals(currentPage) ? "page" : "false" %>">
                            <span class="nav-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
                                    <circle cx="12" cy="7" r="4"/>
                                </svg>
                            </span>
                        <span class="nav-text">Profile</span>
                    </a>

                    <a href="send-money.jsp"
                       class="nav-item <%= "send-money.jsp".equals(currentPage) ? "active" : "" %>"
                       aria-current="<%= "send-money.jsp".equals(currentPage) ? "page" : "false" %>">
                            <span class="nav-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="M5 10l7-7m0 0l7 7m-7-7v18"/>
                                </svg>
                            </span>
                        <span class="nav-text">Send Money</span>
                    </a>

                    <% if ("dashboard.jsp".equals(currentPage)) { %>
                    <button onclick="refreshDashboardData()"
                            class="nav-item nav-button refresh-btn"
                            aria-label="Refresh Dashboard Data">
                                <span class="nav-icon">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <polyline points="23,4 23,10 17,10"/>
                                        <polyline points="1,20 1,14 7,14"/>
                                        <path d="M20.49,9A9,9,0,0,0,5.64,5.64L1,10m22,4-4.64,4.36A9,9,0,0,1,3.51,15"/>
                                    </svg>
                                </span>
                        <span class="nav-text">Refresh</span>
                    </button>
                    <% } %>
                </div>

                <!-- User Section -->
                <div class="user-section">
                    <div class="user-info">
                        <div class="user-avatar">
                                <span class="avatar-text">
                                    <%= userFullName != null ? userFullName.substring(0, 1).toUpperCase() : (username != null ? username.substring(0, 1).toUpperCase() : "U") %>
                                </span>
                        </div>
                        <div class="user-details">
                            <span class="user-name"><%= userFullName != null ? userFullName : (username != null ? username : "User") %></span>
                            <span class="user-role"><%= displayRole %></span>
                        </div>
                    </div>

                    <button onclick="handleLogoutWithConfirmation()"
                            class="logout-btn"
                            aria-label="Logout from UniBank">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                            <polyline points="16,17 21,12 16,7"/>
                            <line x1="21" y1="12" x2="9" y2="12"/>
                        </svg>
                    </button>
                </div>
            </div>

            <!-- Mobile Menu Button -->
            <button id="mobile-menu-button"
                    class="mobile-menu-btn"
                    aria-expanded="false"
                    aria-controls="mobile-menu"
                    aria-label="Toggle Mobile Menu">
                <span class="hamburger-line"></span>
                <span class="hamburger-line"></span>
                <span class="hamburger-line"></span>
            </button>
            <% } else { %>
            <!-- Guest Navigation -->
            <div class="nav-menu">
                <div class="nav-links">
                    <a href="login.jsp"
                       class="nav-item <%= "login.jsp".equals(currentPage) ? "active" : "" %>"
                       aria-current="<%= "login.jsp".equals(currentPage) ? "page" : "false" %>">
                            <span class="nav-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M15 3h6v6M9 21H3v-6M21 3l-9 9M21 21l-9-9"/>
                                </svg>
                            </span>
                        <span class="nav-text">Login</span>
                    </a>

                    <a href="register.jsp"
                       class="nav-item cta-button <%= "register.jsp".equals(currentPage) ? "active" : "" %>"
                       aria-current="<%= "register.jsp".equals(currentPage) ? "page" : "false" %>">
                            <span class="nav-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                                    <circle cx="9" cy="7" r="4"/>
                                    <path d="M22 21v-2a4 4 0 0 0-3-3.87"/>
                                    <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                                </svg>
                            </span>
                        <span class="nav-text">Register</span>
                    </a>
                </div>
            </div>

            <!-- Mobile Menu Button -->
            <button id="mobile-menu-button"
                    class="mobile-menu-btn"
                    aria-expanded="false"
                    aria-controls="mobile-menu"
                    aria-label="Toggle Mobile Menu">
                <span class="hamburger-line"></span>
                <span class="hamburger-line"></span>
                <span class="hamburger-line"></span>
            </button>
            <% } %>
        </div>

        <!-- Mobile Menu -->
        <div id="mobile-menu" class="mobile-menu">
            <div class="mobile-menu-content">
                <% if (isLoggedIn) { %>
                <!-- Authenticated Mobile Menu -->
                <div class="mobile-user-info">
                    <div class="mobile-avatar">
                            <span class="avatar-text">
                                <%= userFullName != null ? userFullName.substring(0, 1).toUpperCase() : (username != null ? username.substring(0, 1).toUpperCase() : "U") %>
                            </span>
                    </div>
                    <div class="mobile-user-details">
                        <span class="mobile-user-name"><%= userFullName != null ? userFullName : (username != null ? username : "User") %></span>
                        <span class="mobile-user-role"><%= displayRole %></span>
                    </div>
                </div>

                <div class="mobile-nav-links">
                    <a href="dashboard.jsp"
                       class="mobile-nav-item <%= "dashboard.jsp".equals(currentPage) ? "active" : "" %>">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="3" width="18" height="18" rx="2" ry="2"/>
                            <line x1="9" y1="9" x2="15" y2="9"/>
                            <line x1="9" y1="15" x2="15" y2="15"/>
                        </svg>
                        <span>Dashboard</span>
                    </a>

                    <a href="account-details.jsp"
                       class="mobile-nav-item <%= "account-details.jsp".equals(currentPage) ? "active" : "" %>">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="1" y="4" width="22" height="16" rx="2" ry="2"/>
                            <line x1="1" y1="10" x2="23" y2="10"/>
                        </svg>
                        <span>Account</span>
                    </a>

                    <a href="profile.jsp"
                       class="mobile-nav-item <%= "profile.jsp".equals(currentPage) ? "active" : "" %>">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
                            <circle cx="12" cy="7" r="4"/>
                        </svg>
                        <span>Profile</span>
                    </a>

                    <a href="send-money.jsp"
                       class="mobile-nav-item <%= "send-money.jsp".equals(currentPage) ? "active" : "" %>">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M5 10l7-7m0 0l7 7m-7-7v18"/>
                        </svg>
                        <span>Send Money</span>
                    </a>

                    <button onclick="handleLogoutWithConfirmation()"
                            class="mobile-nav-item logout-item">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                            <polyline points="16,17 21,12 16,7"/>
                            <line x1="21" y1="12" x2="9" y2="12"/>
                        </svg>
                        <span>Logout</span>
                    </button>
                </div>
                <% } else { %>
                <!-- Guest Mobile Menu -->
                <div class="mobile-nav-links">
                    <a href="login.jsp"
                       class="mobile-nav-item <%= "login.jsp".equals(currentPage) ? "active" : "" %>">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M15 3h6v6M9 21H3v-6M21 3l-9 9M21 21l-9-9"/>
                        </svg>
                        <span>Login</span>
                    </a>

                    <a href="register.jsp"
                       class="mobile-nav-item cta-mobile <%= "register.jsp".equals(currentPage) ? "active" : "" %>">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                            <circle cx="9" cy="7" r="4"/>
                            <path d="M22 21v-2a4 4 0 0 0-3-3.87"/>
                            <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                        </svg>
                        <span>Register</span>
                    </a>
                </div>
                <% } %>
            </div>
        </div>
    </div>
</nav>

<!-- Include Professional Navbar Styles -->
<style>
    /* Professional Navbar Styles */
    .professional-navbar {
        position: fixed;
        top: 0;
        left: 0;
        right: 0;
        z-index: 1000;
        background: linear-gradient(135deg, #1e3a8a 0%, #1e40af 100%);
        box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
        border-bottom: 1px solid rgba(255, 255, 255, 0.1);
    }

    .nav-container {
        max-width: 1200px;
        margin: 0 auto;
        padding: 0 1rem;
    }

    .nav-content {
        display: flex;
        align-items: center;
        justify-content: space-between;
        height: 70px;
    }

    /* Brand Section */
    .nav-brand .brand-link {
        display: flex;
        align-items: center;
        text-decoration: none;
        color: white;
        transition: all 0.3s ease;
    }

    .brand-logo {
        display: flex;
        align-items: center;
        gap: 0.75rem;
    }

    .logo-icon {
        width: 42px;
        height: 42px;
        background: rgba(255, 255, 255, 0.15);
        border-radius: 12px;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        transition: all 0.3s ease;
    }

    .logo-icon svg {
        width: 24px;
        height: 24px;
    }

    .brand-text {
        font-size: 1.5rem;
        font-weight: 700;
        letter-spacing: -0.02em;
    }

    .nav-brand .brand-link:hover .logo-icon {
        background: rgba(255, 255, 255, 0.2);
        transform: translateY(-2px);
    }

    /* Navigation Menu */
    .nav-menu {
        display: flex;
        align-items: center;
        gap: 2rem;
    }

    .nav-links {
        display: flex;
        align-items: center;
        gap: 0.5rem;
    }

    .nav-item {
        display: flex;
        align-items: center;
        gap: 0.5rem;
        padding: 0.75rem 1rem;
        border-radius: 8px;
        color: rgba(255, 255, 255, 0.9);
        text-decoration: none;
        font-weight: 500;
        font-size: 0.875rem;
        transition: all 0.3s ease;
        position: relative;
        background: none;
        border: none;
        cursor: pointer;
    }

    .nav-item:hover {
        background: rgba(255, 255, 255, 0.1);
        color: white;
        transform: translateY(-1px);
    }

    .nav-item.active {
        background: rgba(255, 255, 255, 0.15);
        color: white;
    }

    .nav-item.active::after {
        content: '';
        position: absolute;
        bottom: -2px;
        left: 50%;
        transform: translateX(-50%);
        width: 24px;
        height: 2px;
        background: #fbbf24;
        border-radius: 2px;
    }

    .nav-icon {
        width: 18px;
        height: 18px;
        display: flex;
        align-items: center;
        justify-content: center;
    }

    .nav-icon svg {
        width: 18px;
        height: 18px;
    }

    .cta-button {
        background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
        color: white !important;
        font-weight: 600;
    }

    .cta-button:hover {
        background: linear-gradient(135deg, #d97706 0%, #b45309 100%);
        transform: translateY(-2px);
    }

    .refresh-btn {
        background: rgba(34, 197, 94, 0.2);
        color: #22c55e;
        border: 1px solid rgba(34, 197, 94, 0.3);
    }

    .refresh-btn:hover {
        background: rgba(34, 197, 94, 0.3);
    }

    /* User Section */
    .user-section {
        display: flex;
        align-items: center;
        gap: 1rem;
    }

    .user-info {
        display: flex;
        align-items: center;
        gap: 0.75rem;
    }

    .user-avatar {
        width: 36px;
        height: 36px;
        background: rgba(255, 255, 255, 0.2);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-weight: 600;
        font-size: 0.875rem;
    }

    .user-details {
        display: flex;
        flex-direction: column;
        gap: 0.125rem;
    }

    .user-name {
        color: white;
        font-weight: 600;
        font-size: 0.875rem;
    }

    .user-role {
        color: rgba(255, 255, 255, 0.7);
        font-size: 0.75rem;
    }

    .logout-btn {
        width: 36px;
        height: 36px;
        background: rgba(239, 68, 68, 0.2);
        border: 1px solid rgba(239, 68, 68, 0.3);
        border-radius: 8px;
        display: flex;
        align-items: center;
        justify-content: center;
        color: #ef4444;
        cursor: pointer;
        transition: all 0.3s ease;
    }

    .logout-btn:hover {
        background: rgba(239, 68, 68, 0.3);
        transform: translateY(-1px);
    }

    .logout-btn svg {
        width: 18px;
        height: 18px;
    }

    /* Mobile Menu Button */
    .mobile-menu-btn {
        display: none;
        flex-direction: column;
        justify-content: space-between;
        width: 24px;
        height: 18px;
        background: none;
        border: none;
        cursor: pointer;
        padding: 0;
    }

    .hamburger-line {
        width: 100%;
        height: 2px;
        background: white;
        transition: all 0.3s ease;
        transform-origin: center;
    }

    .mobile-menu-btn[aria-expanded="true"] .hamburger-line:nth-child(1) {
        transform: rotate(45deg) translate(6px, 6px);
    }

    .mobile-menu-btn[aria-expanded="true"] .hamburger-line:nth-child(2) {
        opacity: 0;
    }

    .mobile-menu-btn[aria-expanded="true"] .hamburger-line:nth-child(3) {
        transform: rotate(-45deg) translate(6px, -6px);
    }

    /* Mobile Menu */
    .mobile-menu {
        display: none;
        position: absolute;
        top: 100%;
        left: 0;
        right: 0;
        background: linear-gradient(135deg, #1e3a8a 0%, #1e40af 100%);
        border-top: 1px solid rgba(255, 255, 255, 0.1);
        box-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
    }

    .mobile-menu-content {
        padding: 1.5rem;
    }

    .mobile-user-info {
        display: flex;
        align-items: center;
        gap: 1rem;
        padding: 1rem 0;
        border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        margin-bottom: 1rem;
    }

    .mobile-avatar {
        width: 48px;
        height: 48px;
        background: rgba(255, 255, 255, 0.2);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-weight: 600;
        font-size: 1.125rem;
    }

    .mobile-user-details {
        display: flex;
        flex-direction: column;
        gap: 0.25rem;
    }

    .mobile-user-name {
        color: white;
        font-weight: 600;
        font-size: 1rem;
    }

    .mobile-user-role {
        color: rgba(255, 255, 255, 0.7);
        font-size: 0.875rem;
    }

    .mobile-nav-links {
        display: flex;
        flex-direction: column;
        gap: 0.5rem;
    }

    .mobile-nav-item {
        display: flex;
        align-items: center;
        gap: 0.75rem;
        padding: 1rem;
        border-radius: 8px;
        color: rgba(255, 255, 255, 0.9);
        text-decoration: none;
        font-weight: 500;
        transition: all 0.3s ease;
        background: none;
        border: none;
        cursor: pointer;
        width: 100%;
        text-align: left;
    }

    .mobile-nav-item:hover {
        background: rgba(255, 255, 255, 0.1);
        color: white;
    }

    .mobile-nav-item.active {
        background: rgba(255, 255, 255, 0.15);
        color: white;
    }

    .mobile-nav-item svg {
        width: 20px;
        height: 20px;
    }

    .cta-mobile {
        background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
        color: white !important;
        font-weight: 600;
    }

    .cta-mobile:hover {
        background: linear-gradient(135deg, #d97706 0%, #b45309 100%);
    }

    .logout-item {
        color: #ef4444 !important;
        border: 1px solid rgba(239, 68, 68, 0.3);
        margin-top: 0.5rem;
    }

    .logout-item:hover {
        background: rgba(239, 68, 68, 0.1);
        color: #ef4444 !important;
    }

    /* Responsive Design */
    @media (max-width: 768px) {
        .nav-menu {
            display: none;
        }

        .mobile-menu-btn {
            display: flex;
        }

        .mobile-menu[aria-expanded="true"] {
            display: block;
        }

        .user-details {
            display: none;
        }
    }

    @media (max-width: 640px) {
        .nav-container {
            padding: 0 0.75rem;
        }

        .nav-content {
            height: 60px;
        }

        .brand-text {
            font-size: 1.25rem;
        }

        .logo-icon {
            width: 36px;
            height: 36px;
        }

        .logo-icon svg {
            width: 20px;
            height: 20px;
        }
    }
</style>

<!-- Include Professional Navbar JavaScript -->
<script>
    document.addEventListener('DOMContentLoaded', function() {
        const mobileMenuButton = document.getElementById('mobile-menu-button');
        const mobileMenu = document.getElementById('mobile-menu');

        if (mobileMenuButton && mobileMenu) {
            mobileMenuButton.addEventListener('click', function() {
                const isExpanded = mobileMenuButton.getAttribute('aria-expanded') === 'true';

                mobileMenuButton.setAttribute('aria-expanded', !isExpanded);
                mobileMenu.setAttribute('aria-expanded', !isExpanded);

                if (!isExpanded) {
                    mobileMenu.style.display = 'block';
                } else {
                    mobileMenu.style.display = 'none';
                }
            });

            document.addEventListener('click', function(event) {
                if (!mobileMenuButton.contains(event.target) && !mobileMenu.contains(event.target)) {
                    mobileMenuButton.setAttribute('aria-expanded', 'false');
                    mobileMenu.setAttribute('aria-expanded', 'false');
                    mobileMenu.style.display = 'none';
                }
            });
        }

        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const target = document.querySelector(this.getAttribute('href'));
                if (target) {
                    target.scrollIntoView({
                        behavior: 'smooth'
                    });
                }
            });
        });
    });

    function handleLogoutWithConfirmation() {
        showConfirmationToast(
            'Are you sure you want to logout?',
            function() {
                showLoadingToast('Logging out...');
                
                fetch('logout', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    credentials: 'same-origin'
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        showSuccessToast('Logout successful! Redirecting...');
                        setTimeout(() => {
                            window.location.href = 'login.jsp?logout=true';
                        }, 1000);
                    } else {
                        showErrorToast('Logout failed. Please try again.');
                    }
                })
                .catch(error => {
                    console.error('Logout error:', error);
                    showErrorToast('An error occurred during logout. Please try again.');
                });
            },
            function() {
                showInfoToast('Logout cancelled');
            }
        );
    }

    function refreshDashboardData() {
        location.reload();
    }
</script>

<!-- Add toast-utils.js import if not already present -->
<!-- Toastify CSS -->
<link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/toastify-js/src/toastify.min.css">
<!-- Toastify JS -->
<script type="text/javascript" src="https://cdn.jsdelivr.net/npm/toastify-js"></script>
<!-- Toast Utilities -->
<script src="${pageContext.request.contextPath}/assets/js/toast-utils.js"></script>
