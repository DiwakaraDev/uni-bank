<%--
  Professional Footer Component
  UniBank - Modern Banking Footer
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Get current year for copyright
    int currentYear = java.time.Year.now().getValue();

    // Get user session data
    // Handle isLoggedIn as Boolean or String
    Object isLoggedInObj = session.getAttribute("isLoggedIn");
    Boolean isLoggedIn = false;
    if (isLoggedInObj instanceof Boolean) {
        isLoggedIn = (Boolean) isLoggedInObj;
    } else if (isLoggedInObj instanceof String) {
        isLoggedIn = Boolean.parseBoolean((String) isLoggedInObj);
    }
    String username = (String) session.getAttribute("username");
    String userFullName = (String) session.getAttribute("userFullName");
%>

<!-- Professional Footer -->
<footer class="professional-footer" role="contentinfo" aria-label="Footer">
    <div class="footer-background"></div>
    <div class="glass-footer">
        <div class="footer-container">
            <div class="footer-content">
                <!-- Brand Section -->
                <div class="footer-brand">
                    <div class="footer-logo">
                        <div class="logo-icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 2L2 7v10c0 5.55 3.84 10 9 11 5.16-1 9-5.45 9-11V7l-10-5z"/>
                                <path d="M9 12l2 2 4-4"/>
                            </svg>
                        </div>
                        <span class="brand-text">UniBank</span>
                    </div>
                    <p class="footer-tagline">Secure Banking for Your Future</p>
                </div>

                <!-- Navigation Links -->
                <div class="footer-nav">
                    <div class="footer-column">
                        <h3 class="footer-title">Services</h3>
                        <ul class="footer-links">
                            <% if (isLoggedIn != null && isLoggedIn) { %>
                            <li><a href="dashboard.jsp" class="footer-link">Dashboard</a></li>
                            <li><a href="account-details.jsp" class="footer-link">Account Details</a></li>
                            <li><a href="profile.jsp" class="footer-link">Profile</a></li>
                            <% } else { %>
                            <li><a href="index.jsp" class="footer-link">Home</a></li>
                            <li><a href="login.jsp" class="footer-link">Login</a></li>
                            <li><a href="register.jsp" class="footer-link">Register</a></li>
                            <% } %>
                        </ul>
                    </div>

                    <div class="footer-column">
                        <h3 class="footer-title">Banking</h3>
                        <ul class="footer-links">
                            <li><a href="#" class="footer-link">Online Banking</a></li>
                            <li><a href="#" class="footer-link">Mobile Banking</a></li>
                            <li><a href="#" class="footer-link">ATM Locations</a></li>
                            <li><a href="#" class="footer-link">Rates & Fees</a></li>
                        </ul>
                    </div>

                    <div class="footer-column">
                        <h3 class="footer-title">Support</h3>
                        <ul class="footer-links">
                            <li><a href="#" class="footer-link">Help Center</a></li>
                            <li><a href="#" class="footer-link">Contact Us</a></li>
                            <li><a href="#" class="footer-link">Security</a></li>
                            <li><a href="#" class="footer-link">Privacy Policy</a></li>
                        </ul>
                    </div>

                    <div class="footer-column">
                        <h3 class="footer-title">Connect</h3>
                        <div class="social-links">
                            <a href="#" class="social-link" aria-label="Facebook">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z"/>
                                </svg>
                            </a>
                            <a href="#" class="social-link" aria-label="Twitter">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M23 3a10.9 10.9 0 0 1-3.14 1.53 4.48 4.48 0 0 0-7.86 3v1A10.66 10.66 0 0 1 3 4s-4 9 5 13a11.64 11.64 0 0 1-7 2c9 5 20 0 20-11.5a4.5 4.5 0 0 0-.08-.83A7.72 7.72 0 0 0 23 3z"/>
                                </svg>
                            </a>
                            <a href="#" class="social-link" aria-label="LinkedIn">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z"/>
                                    <rect x="2" y="9" width="4" height="12"/>
                                    <circle cx="4" cy="4" r="2"/>
                                </svg>
                            </a>
                            <a href="#" class="social-link" aria-label="Instagram">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <rect x="2" y="2" width="20" height="20" rx="5" ry="5"/>
                                    <path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"/>
                                    <line x1="17.5" y1="6.5" x2="17.51" y2="6.5"/>
                                </svg>
                            </a>
                        </div>
                        <div class="contact-info">
                            <p class="contact-item">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"/>
                                </svg>
                                1-800-UNIBANK
                            </p>
                            <p class="contact-item">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/>
                                    <polyline points="22,6 12,13 2,6"/>
                                </svg>
                                support@unibank.com
                            </p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Footer Bottom -->
            <div class="footer-bottom">
                <div class="footer-bottom-content">
                    <div class="footer-legal">
                        <p class="copyright">© <%= currentYear %> UniBank. All rights reserved.</p>
                        <div class="legal-links">
                            <a href="#" class="legal-link">Terms of Service</a>
                            <span class="separator">|</span>
                            <a href="#" class="legal-link">Privacy Policy</a>
                            <span class="separator">|</span>
                            <a href="#" class="legal-link">Security</a>
                            <span class="separator">|</span>
                            <a href="#" class="legal-link">Accessibility</a>
                        </div>
                    </div>

                    <div class="footer-badges">
                        <div class="security-badge">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                                <path d="M9 12l2 2 4-4"/>
                            </svg>
                            <span>FDIC Insured</span>
                        </div>
                        <div class="security-badge">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
                                <circle cx="12" cy="16" r="1"/>
                                <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                            </svg>
                            <span>SSL Secured</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</footer>

<!-- Professional Footer Styles -->
<style>
    .professional-footer {
        position: relative;
        background: linear-gradient(135deg, #1e3a8a 0%, #1e40af 100%);
        color: white;
        margin-top: auto;
    }

    .footer-background {
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background: linear-gradient(135deg, #1e3a8a 0%, #1e40af 100%);
        opacity: 0.95;
    }

    .glass-footer {
        position: relative;
        backdrop-filter: blur(10px);
        border-top: 1px solid rgba(255, 255, 255, 0.1);
    }

    .footer-container {
        max-width: 1200px;
        margin: 0 auto;
        padding: 0 1rem;
    }

    .footer-content {
        padding: 3rem 0 2rem;
        display: grid;
        grid-template-columns: 1fr 2fr;
        gap: 3rem;
    }

    .footer-brand {
        display: flex;
        flex-direction: column;
        gap: 1rem;
    }

    .footer-logo {
        display: flex;
        align-items: center;
        gap: 0.75rem;
    }

    .footer-logo .logo-icon {
        width: 48px;
        height: 48px;
        background: rgba(255, 255, 255, 0.15);
        border-radius: 12px;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
    }

    .footer-logo .logo-icon svg {
        width: 28px;
        height: 28px;
    }

    .footer-logo .brand-text {
        font-size: 1.75rem;
        font-weight: 700;
        color: white;
    }

    .footer-tagline {
        font-size: 1rem;
        color: rgba(255, 255, 255, 0.8);
        margin: 0;
    }

    .footer-nav {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 2rem;
    }

    .footer-title {
        font-size: 1.125rem;
        font-weight: 600;
        color: white;
        margin: 0 0 1rem 0;
    }

    .footer-links {
        list-style: none;
        padding: 0;
        margin: 0;
        display: flex;
        flex-direction: column;
        gap: 0.5rem;
    }

    .footer-link {
        color: rgba(255, 255, 255, 0.8);
        text-decoration: none;
        font-size: 0.875rem;
        transition: color 0.3s ease;
    }

    .footer-link:hover {
        color: white;
    }

    .social-links {
        display: flex;
        gap: 1rem;
        margin-bottom: 1.5rem;
    }

    .social-link {
        width: 40px;
        height: 40px;
        background: rgba(255, 255, 255, 0.1);
        border-radius: 8px;
        display: flex;
        align-items: center;
        justify-content: center;
        color: rgba(255, 255, 255, 0.8);
        text-decoration: none;
        transition: all 0.3s ease;
    }

    .social-link:hover {
        background: rgba(255, 255, 255, 0.2);
        color: white;
        transform: translateY(-2px);
    }

    .social-link svg {
        width: 20px;
        height: 20px;
    }

    .contact-info {
        display: flex;
        flex-direction: column;
        gap: 0.75rem;
    }

    .contact-item {
        display: flex;
        align-items: center;
        gap: 0.5rem;
        color: rgba(255, 255, 255, 0.8);
        font-size: 0.875rem;
        margin: 0;
    }

    .contact-item svg {
        width: 16px;
        height: 16px;
    }

    .footer-bottom {
        border-top: 1px solid rgba(255, 255, 255, 0.1);
        padding: 1.5rem 0;
    }

    .footer-bottom-content {
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 1rem;
    }

    .footer-legal {
        display: flex;
        flex-direction: column;
        gap: 0.5rem;
    }

    .copyright {
        color: rgba(255, 255, 255, 0.8);
        font-size: 0.875rem;
        margin: 0;
    }

    .legal-links {
        display: flex;
        align-items: center;
        gap: 0.5rem;
        flex-wrap: wrap;
    }

    .legal-link {
        color: rgba(255, 255, 255, 0.7);
        text-decoration: none;
        font-size: 0.75rem;
        transition: color 0.3s ease;
    }

    .legal-link:hover {
        color: white;
    }

    .separator {
        color: rgba(255, 255, 255, 0.5);
        font-size: 0.75rem;
    }

    .footer-badges {
        display: flex;
        gap: 1rem;
    }

    .security-badge {
        display: flex;
        align-items: center;
        gap: 0.5rem;
        background: rgba(255, 255, 255, 0.1);
        padding: 0.5rem 1rem;
        border-radius: 6px;
        color: rgba(255, 255, 255, 0.9);
        font-size: 0.75rem;
        font-weight: 500;
    }

    .security-badge svg {
        width: 16px;
        height: 16px;
    }

    /* Responsive Design */
    @media (max-width: 768px) {
        .footer-content {
            grid-template-columns: 1fr;
            gap: 2rem;
            text-align: center;
        }

        .footer-nav {
            grid-template-columns: repeat(2, 1fr);
        }

        .footer-bottom-content {
            flex-direction: column;
            text-align: center;
        }

        .legal-links {
            justify-content: center;
        }

        .footer-badges {
            justify-content: center;
        }
    }

    @media (max-width: 480px) {
        .footer-nav {
            grid-template-columns: 1fr;
        }

        .footer-badges {
            flex-direction: column;
            align-items: center;
        }
    }
</style>
