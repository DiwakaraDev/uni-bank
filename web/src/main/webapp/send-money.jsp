<%--
  Send Money Page
  UniBank - Professional Money Transfer Interface
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Check if user is logged in with flexible type handling
    Object isLoggedInObj = session.getAttribute("isLoggedIn");
    boolean isLoggedIn = false;

    if (isLoggedInObj instanceof Boolean) {
        isLoggedIn = (Boolean) isLoggedInObj;
    } else if (isLoggedInObj instanceof String) {
        isLoggedIn = "true".equalsIgnoreCase((String) isLoggedInObj);
    }

    if (!isLoggedIn) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String username = (String) session.getAttribute("username");
    String userFullName = (String) session.getAttribute("userFullName");
    String userEmail = (String) session.getAttribute("userEmail");
    
    // Handle accountId and userId with proper type conversion
    String accountIdStr = (String) session.getAttribute("accountId");
    String userIdStr = (String) session.getAttribute("userId");
    
    Integer accountId = null;
    Integer userId = null;
    
    if (accountIdStr != null && !accountIdStr.trim().isEmpty()) {
        try {
            accountId = Integer.parseInt(accountIdStr);
        } catch (NumberFormatException e) {
            // Log error or handle invalid format
            accountId = null;
        }
    }
    
    if (userIdStr != null && !userIdStr.trim().isEmpty()) {
        try {
            userId = Integer.parseInt(userIdStr);
        } catch (NumberFormatException e) {
            // Log error or handle invalid format
            userId = null;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Send Money - UniBank</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <!-- Glass Navbar CSS -->
    <link rel="stylesheet" href="assets/css/glass-navbar.css">
    <!-- Toastify CSS -->
    <link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/toastify-js/src/toastify.min.css">
    <!-- Toastify JS -->
    <script type="text/javascript" src="https://cdn.jsdelivr.net/npm/toastify-js"></script>
    <!-- Toast Utilities -->
    <script src="assets/js/toast-utils.js"></script>
    <!-- Send Money JS -->
    <script src="assets/js/sendMoney.js" defer></script>
    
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
    
    <style>
        body {
            opacity: 0;
            transition: opacity 0.5s ease-in-out;
            background: linear-gradient(135deg, 
                rgba(59, 130, 246, 0.08) 0%, 
                rgba(147, 197, 253, 0.05) 25%, 
                rgba(219, 234, 254, 0.03) 50%, 
                rgba(147, 197, 253, 0.05) 75%, 
                rgba(59, 130, 246, 0.08) 100%);
            background-attachment: fixed;
            min-height: 100vh;
        }
        
        body.loaded {
            opacity: 1;
        }
        
        .professional-container {
            backdrop-filter: blur(20px) saturate(180%);
            background: linear-gradient(135deg, 
                rgba(255, 255, 255, 0.95) 0%, 
                rgba(255, 255, 255, 0.9) 50%, 
                rgba(255, 255, 255, 0.95) 100%);
            border: 1px solid rgba(59, 130, 246, 0.1);
            box-shadow: 
                0 25px 50px -12px rgba(59, 130, 246, 0.25),
                0 8px 16px -8px rgba(59, 130, 246, 0.1),
                inset 0 1px 0 rgba(255, 255, 255, 0.8);
            position: relative;
            overflow: hidden;
        }
        
        .professional-container::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, 
                #1e40af 0%, 
                #3b82f6 50%, 
                #1e40af 100%);
            box-shadow: 0 2px 8px rgba(59, 130, 246, 0.4);
        }
        
        .form-group {
            position: relative;
            margin-bottom: 1.5rem;
        }
        
        .form-label {
            color: #1e40af;
            font-weight: 600;
            font-size: 0.9rem;
            margin-bottom: 0.5rem;
            display: block;
            position: relative;
        }
        
        .form-label::before {
            content: '';
            position: absolute;
            left: -12px;
            top: 50%;
            transform: translateY(-50%);
            width: 3px;
            height: 16px;
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            border-radius: 2px;
        }
        
        .form-input {
            width: 100%;
            padding: 1rem 1.25rem;
            border: 2px solid rgba(59, 130, 246, 0.1);
            border-radius: 12px;
            font-size: 1rem;
            background: rgba(255, 255, 255, 0.8);
            backdrop-filter: blur(10px);
            transition: all 0.3s ease;
            position: relative;
        }
        
        .form-input:focus {
            outline: none;
            border-color: #3b82f6;
            box-shadow: 
                0 0 0 3px rgba(59, 130, 246, 0.1),
                0 8px 25px rgba(59, 130, 246, 0.15);
            background: rgba(255, 255, 255, 0.95);
        }
        
        .form-input:hover {
            border-color: rgba(59, 130, 246, 0.3);
        }
        
        .btn-primary {
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            color: white;
            border: none;
            padding: 1rem 2rem;
            border-radius: 12px;
            font-weight: 600;
            font-size: 1rem;
            cursor: pointer;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
            box-shadow: 0 8px 25px rgba(59, 130, 246, 0.3);
        }
        
        .btn-primary::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, 
                transparent, 
                rgba(255, 255, 255, 0.2), 
                transparent);
            transition: left 0.5s ease;
        }
        
        .btn-primary:hover::before {
            left: 100%;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 35px rgba(59, 130, 246, 0.4);
        }
        
        .btn-primary:active {
            transform: translateY(0);
        }
        
        .btn-secondary {
            background: linear-gradient(135deg, #6b7280 0%, #9ca3af 100%);
            color: white;
            border: none;
            padding: 1rem 2rem;
            border-radius: 12px;
            font-weight: 600;
            font-size: 1rem;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 8px 25px rgba(107, 114, 128, 0.3);
        }
        
        .btn-secondary:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 35px rgba(107, 114, 128, 0.4);
        }
        
        .radio-group {
            display: flex;
            gap: 1.5rem;
            margin-top: 0.5rem;
        }
        
        .radio-option {
            display: flex;
            align-items: center;
            cursor: pointer;
            padding: 0.75rem 1rem;
            border: 2px solid rgba(59, 130, 246, 0.1);
            border-radius: 8px;
            transition: all 0.3s ease;
            background: rgba(255, 255, 255, 0.5);
            backdrop-filter: blur(5px);
        }
        
        .radio-option:hover {
            border-color: rgba(59, 130, 246, 0.3);
            background: rgba(255, 255, 255, 0.8);
        }
        
        .radio-option.selected {
            border-color: #3b82f6;
            background: rgba(59, 130, 246, 0.1);
        }
        
        .radio-input {
            appearance: none;
            width: 1.25rem;
            height: 1.25rem;
            border: 2px solid #3b82f6;
            border-radius: 50%;
            margin-right: 0.75rem;
            position: relative;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .radio-input:checked {
            background-color: #3b82f6;
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.2);
        }
        
        .radio-input:checked::before {
            content: '';
            position: absolute;
            top: 50%;
            left: 50%;
            width: 0.5rem;
            height: 0.5rem;
            background-color: white;
            border-radius: 50%;
            transform: translate(-50%, -50%);
        }
        
        .datetime-container {
            max-height: 0;
            overflow: hidden;
            transition: max-height 0.4s ease;
        }
        
        .datetime-container.show {
            max-height: 120px;
        }
        
        .balance-display {
            position: fixed;
            bottom: 2rem;
            right: 2rem;
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            color: white;
            padding: 1rem 1.5rem;
            border-radius: 12px;
            box-shadow: 0 8px 25px rgba(59, 130, 246, 0.3);
            backdrop-filter: blur(10px);
            transform: translateY(100px);
            opacity: 0;
            transition: all 0.3s ease;
            z-index: 1000;
        }
        
        .balance-display.show {
            transform: translateY(0);
            opacity: 1;
        }
        
        .loading-spinner {
            border: 3px solid rgba(255, 255, 255, 0.3);
            border-top: 3px solid white;
            border-radius: 50%;
            width: 20px;
            height: 20px;
            animation: spin 1s linear infinite;
            margin-left: 0.5rem;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .page-header {
            text-align: center;
            margin-bottom: 2rem;
            position: relative;
        }
        
        .page-title {
            font-size: 2.5rem;
            font-weight: 700;
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 0.5rem;
        }
        
        .page-subtitle {
            color: #6b7280;
            font-size: 1.1rem;
            font-weight: 500;
        }
        
        .char-counter {
            position: absolute;
            bottom: 0.5rem;
            right: 0.75rem;
            font-size: 0.75rem;
            color: #6b7280;
            background: rgba(255, 255, 255, 0.9);
            padding: 0.25rem 0.5rem;
            border-radius: 4px;
        }
        
        .form-group {
            position: relative;
        }
        
        .form-group.has-counter textarea {
            padding-bottom: 2.5rem;
        }
        
        @media (max-width: 640px) {
            .radio-group {
                flex-direction: column;
                gap: 0.75rem;
            }
            
            .balance-display {
                bottom: 1rem;
                right: 1rem;
                left: 1rem;
            }
        }
        
        /* Toast Notification Styles for Professional Integration */
        .uni-bank-toast {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            backdrop-filter: blur(10px);
            z-index: 9999;
        }
        
        .toast-content {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 4px 8px;
        }
        
        .toast-icon {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }
        
        .toast-message {
            flex: 1;
            font-weight: 500;
            line-height: 1.5;
        }
        
        .toast-confirmation {
            display: flex;
            flex-direction: column;
            gap: 12px;
            padding: 8px;
        }
        
        .toast-confirmation-message {
            font-weight: 500;
            line-height: 1.5;
        }
        
        .toast-confirmation-buttons {
            display: flex;
            gap: 8px;
            justify-content: flex-end;
        }
        
        .toast-btn {
            padding: 6px 12px;
            border-radius: 6px;
            border: none;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s ease;
            font-size: 12px;
        }
        
        .toast-btn-confirm {
            background: rgba(255, 255, 255, 0.9);
            color: #1e40af;
        }
        
        .toast-btn-confirm:hover {
            background: white;
            transform: translateY(-1px);
        }
        
        .toast-btn-cancel {
            background: rgba(255, 255, 255, 0.2);
            color: white;
        }
        
        .toast-btn-cancel:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: translateY(-1px);
        }
        
        .toast-spinner {
            display: flex;
            align-items: center;
            gap: 2px;
            width: 20px;
            height: 20px;
        }
        
        .spinner-bounce1, .spinner-bounce2 {
            width: 6px;
            height: 6px;
            background-color: #333;
            border-radius: 50%;
            animation: toast-spinner-bounce 1.4s infinite ease-in-out both;
        }
        
        .spinner-bounce2 {
            animation-delay: -0.16s;
        }
        
        @keyframes toast-spinner-bounce {
            0%, 80%, 100% {
                transform: scale(0);
            } 40% {
                transform: scale(1.0);
            }
        }
        
        /* Enhanced toaster positioning for this page */
        .toastify.on.toastify-top.toastify-right {
            top: 100px; /* Account for navbar */
            right: 20px;
        }
        
        /* Professional loading state for forms */
        .form-submitting {
            opacity: 0.7;
            pointer-events: none;
        }
        
        .form-submitting .btn-primary {
            background: linear-gradient(135deg, #6b7280 0%, #9ca3af 100%);
            cursor: not-allowed;
        }
    </style>
</head>
<body class="bg-gray-50 min-h-screen">
    <!-- Include Shared Navigation -->
    <jsp:include page="WEB-INF/includes/navbar.jsp" />

    <!-- Main Content -->
    <div class="pt-24 min-h-screen flex items-center justify-center p-4">
        <div class="professional-container rounded-3xl max-w-lg w-full p-8">
            <!-- Page Header -->
            <div class="page-header">
                <h1 class="page-title">Send Money</h1>
                <p class="page-subtitle">Transfer funds securely to another account</p>
            </div>

            <!-- Send Money Form -->
            <form id="sendMoneyForm" class="space-y-6">
                <!-- From Account -->
                <div class="form-group">
                    <label for="fromAccount" class="form-label">
                        From Account
                    </label>
                    <select id="fromAccount" name="fromAccount" class="form-input" required>
                        <option value="">Loading your accounts...</option>
                    </select>
                </div>

                <!-- To Account -->
                <div class="form-group">
                    <label for="toAccount" class="form-label">
                        Recipient Account ID
                    </label>
                    <input type="number" 
                           id="toAccount" 
                           name="toAccount" 
                           placeholder="Enter recipient's account ID" 
                           class="form-input"
                           required>
                </div>

                <!-- Amount -->
                <div class="form-group">
                    <label for="amount" class="form-label">
                        Amount (LKR)
                    </label>
                    <input type="number" 
                           id="amount" 
                           name="amount" 
                           placeholder="0.00" 
                           step="0.01" 
                           min="0.01" 
                           max="1000000"
                           class="form-input"
                           required>
                </div>

                <!-- Transfer Type -->
                <div class="form-group">
                    <label class="form-label">Transfer Type</label>
                    <div class="radio-group">
                        <label class="radio-option selected">
                            <input type="radio" 
                                   name="transferType" 
                                   value="immediate" 
                                   class="radio-input" 
                                   checked>
                            <span>Immediate Transfer</span>
                        </label>
                        <label class="radio-option">
                            <input type="radio" 
                                   name="transferType" 
                                   value="scheduled" 
                                   class="radio-input">
                            <span>Scheduled Transfer</span>
                        </label>
                    </div>
                </div>

                <!-- DateTime Picker (Hidden by default) -->
                <div id="datetimeContainer" class="datetime-container">
                    <div class="form-group">
                        <label for="scheduledTime" class="form-label">
                            Scheduled Date & Time
                        </label>
                        <input type="datetime-local" 
                               id="scheduledTime" 
                               name="scheduledTime" 
                               class="form-input">
                    </div>
                </div>

                <!-- Description -->
                <div class="form-group has-counter">
                    <label for="description" class="form-label">
                        Description (Optional)
                    </label>
                    <textarea id="description" 
                              name="description" 
                              placeholder="Enter transfer description..." 
                              rows="3" 
                              maxlength="255"
                              class="form-input resize-none"></textarea>
                    <div class="char-counter">
                        <span id="charCount">0</span>/255 characters
                    </div>
                </div>

                <!-- Action Buttons -->
                <div class="space-y-4 pt-4">
                    <!-- Submit Button -->
                    <button type="submit" id="submitBtn" class="btn-primary w-full flex items-center justify-center">
                        <span id="submitText">Send Money</span>
                        <div id="loadingSpinner" class="loading-spinner hidden"></div>
                    </button>

                    <!-- Cancel Button -->
                    <button type="button" id="cancelBtn" class="btn-secondary w-full">
                        Cancel
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Balance Display -->
    <div id="balanceDisplay" class="balance-display">
        <div style="font-size: 0.9rem; opacity: 0.9; margin-bottom: 0.25rem;">Available Balance</div>
        <div id="balanceAmount" style="font-size: 1.2rem; font-weight: 700;">LKR 0.00</div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const body = document.body;
            const form = document.getElementById('sendMoneyForm');
            const radioOptions = document.querySelectorAll('.radio-option');
            const datetimeContainer = document.getElementById('datetimeContainer');
            const description = document.getElementById('description');
            const charCount = document.getElementById('charCount');
            const balanceDisplay = document.getElementById('balanceDisplay');
            const cancelBtn = document.getElementById('cancelBtn');
            
            setTimeout(() => {
                body.classList.add('loaded');
            }, 100);
            
            setTimeout(() => {
                balanceDisplay.classList.add('show');
            }, 800);
            
            radioOptions.forEach(option => {
                option.addEventListener('click', function() {
                    radioOptions.forEach(opt => opt.classList.remove('selected'));
                    this.classList.add('selected');
                    
                    const input = this.querySelector('input');
                    input.checked = true;
                    
                    input.dispatchEvent(new Event('change'));
                    
                    if (input.value === 'scheduled') {
                        datetimeContainer.classList.add('show');
                    } else {
                        datetimeContainer.classList.remove('show');
                    }
                });
            });
            
            description.addEventListener('input', function() {
                charCount.textContent = this.value.length;
                
                if (this.value.length > 200) {
                    charCount.style.color = '#f59e0b';
                } else if (this.value.length > 240) {
                    charCount.style.color = '#ef4444';
                } else {
                    charCount.style.color = '#6b7280';
                }
            });
            
            cancelBtn.addEventListener('click', function() {
                if (typeof showConfirmationToast === 'function') {
                    showConfirmationToast(
                        'Are you sure you want to cancel this transfer?',
                        function() {
                            if (typeof showLoadingToast === 'function') {
                                showLoadingToast('Redirecting to dashboard...');
                            }
                            
                            setTimeout(() => {
                                window.location.href = 'dashboard.jsp';
                            }, 500);
                        }
                    );
                } else {
                    if (confirm('Are you sure you want to cancel this transfer?')) {
                        window.location.href = 'dashboard.jsp';
                    }
                }
            });
            
            const inputs = document.querySelectorAll('.form-input');
            inputs.forEach(input => {
                input.addEventListener('blur', function() {
                    validateField(this);
                });
                
                input.addEventListener('input', function() {
                    if (this.style.borderColor === '#ef4444') {
                        this.style.borderColor = '';
                    }
                });
            });
            
            function validateField(field) {
                const value = field.value.trim();
                const isRequired = field.hasAttribute('required');
                
                if (isRequired && value === '') {
                    field.style.borderColor = '#ef4444';
                    return false;
                }
                
                if (field.name === 'amount') {
                    const amount = parseFloat(value);
                    if (isNaN(amount) || amount <= 0) {
                        field.style.borderColor = '#ef4444';
                        return false;
                    }
                }
                
                if (field.name === 'toAccount') {
                    const accountId = parseInt(value);
                    if (isNaN(accountId) || accountId <= 0) {
                        field.style.borderColor = '#ef4444';
                        return false;
                    }
                }
                
                field.style.borderColor = '';
                return true;
            }
            
            form.addEventListener('submit', function(e) {
                // Add visual feedback during form submission
                form.classList.add('form-submitting');
                
                if (typeof showLoadingToast === 'function') {
                    showLoadingToast('Processing your transfer...');
                }
                
                setTimeout(() => {
                    form.classList.remove('form-submitting');
                }, 3000);
            });
            
            const urlParams = new URLSearchParams(window.location.search);
            const message = urlParams.get('message');
            const type = urlParams.get('type');
            
            if (message && type) {
                setTimeout(() => {
                    if (type === 'success' && typeof showSuccessToast === 'function') {
                        showSuccessToast(decodeURIComponent(message));
                    } else if (type === 'error' && typeof showErrorToast === 'function') {
                        showErrorToast(decodeURIComponent(message));
                    }
                    
                    window.history.replaceState({}, document.title, window.location.pathname);
                }, 1000);
            }
            
            const amountInput = document.getElementById('amount');
            if (amountInput) {
                amountInput.addEventListener('input', function() {
                    let value = this.value.replace(/[^\d.]/g, '');
                    if (value.split('.').length > 2) {
                        value = value.substring(0, value.lastIndexOf('.'));
                    }
                    this.value = value;
                });
                
                amountInput.addEventListener('blur', function() {
                    if (this.value && !isNaN(this.value)) {
                        this.value = parseFloat(this.value).toFixed(2);
                    }
                });
            }
            
            if (!urlParams.has('message')) {
                setTimeout(() => {
                    if (typeof showInfoToast === 'function') {
                        showInfoToast('Select your account and enter transfer details');
                    }
                }, 1500);
            }
        });
    </script>
</body>
</html>
