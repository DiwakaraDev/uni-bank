const loginForm = document.getElementById('loginForm');
const usernameInput = document.getElementById('username');
const passwordInput = document.getElementById('password');
const rememberCheckbox = document.getElementById('remember');
const loadingSpinner = document.querySelector('.loading-spinner');

let loginAttempts = parseInt(localStorage.getItem('adminLoginAttempts') || '0');
const MAX_LOGIN_ATTEMPTS = 5;
const LOCKOUT_DURATION = 15 * 60 * 1000; // 15 minutes in milliseconds
let isSubmitting = false;

document.addEventListener('DOMContentLoaded', () => {
    initializeForm();
    setupEventListeners();
});

function initializeForm() {
    const rememberedUser = localStorage.getItem('rememberAdminUser');
    if (rememberedUser) {
        usernameInput.value = rememberedUser;
        rememberCheckbox.checked = true;
    }

    checkLockoutStatus();
}

function setupEventListeners() {
    if (loginForm) {
        loginForm.addEventListener('submit', (e) => {
            e.preventDefault();
            submitLogin();
        });

        usernameInput.addEventListener('input', () => validateField(usernameInput));
        passwordInput.addEventListener('input', () => validateField(passwordInput));

        [usernameInput, passwordInput].forEach(input => {
            input.addEventListener('keypress', (e) => {
                if (e.key === 'Enter') {
                    e.preventDefault();
                    submitLogin();
                }
            });
        });
    } else {
        console.error('Login form not found');
    }
}

function validateLoginForm() {
    let isValid = true;

    if (!usernameInput.value.trim()) {
        showError(usernameInput, 'Username is required');
        isValid = false;
    } else if (usernameInput.value.trim().length < 3) {
        showError(usernameInput, 'Username must be at least 3 characters');
        isValid = false;
    } else {
        clearError(usernameInput);
    }

    if (!passwordInput.value) {
        showError(passwordInput, 'Password is required');
        isValid = false;
    } else if (passwordInput.value.length < 8) {
        showError(passwordInput, 'Password must be at least 8 characters');
        isValid = false;
    } else {
        clearError(passwordInput);
    }

    return isValid;
}

function validateField(input) {
    if (!input.value.trim()) {
        showError(input, `${input.name} is required`);
    } else if (input.value.trim().length < (input.name === 'password' ? 8 : 3)) {
        showError(input, `${input.name} is too short`);
    } else {
        clearError(input);
    }
}

function showError(input, message) {
    const formGroup = input.closest('.form-group');
    let errorDisplay = formGroup.querySelector('.error-message');
    
    if (!errorDisplay) {
        errorDisplay = document.createElement('div');
        errorDisplay.className = 'error-message text-red-300 text-sm mt-1';
        formGroup.appendChild(errorDisplay);
    }
    
    errorDisplay.textContent = message;
    input.classList.add('border-red-500');
}

function clearError(input) {
    const formGroup = input.closest('.form-group');
    const errorDisplay = formGroup.querySelector('.error-message');
    if (errorDisplay) {
        errorDisplay.remove();
    }
    input.classList.remove('border-red-500');
}

function collectLoginData() {
    return {
        username: usernameInput.value.trim(),
        password: passwordInput.value,
        remember: rememberCheckbox.checked
    };
}

function checkLockoutStatus() {
    const lockoutEnd = localStorage.getItem('adminLoginLockoutEnd');
    if (lockoutEnd) {
        const remainingTime = parseInt(lockoutEnd) - Date.now();
        if (remainingTime > 0) {
            const minutes = Math.ceil(remainingTime / 60000);
            showErrorToast(`Account is locked. Try again in ${minutes} minutes.`);
            return true;
        } else {
            clearLockout();
        }
    }
    return false;
}

function handleLoginFailure(status, result) {
    loginAttempts++;
    localStorage.setItem('adminLoginAttempts', loginAttempts);

    if (loginAttempts >= MAX_LOGIN_ATTEMPTS) {
        const lockoutEnd = Date.now() + LOCKOUT_DURATION;
        localStorage.setItem('adminLoginLockoutEnd', lockoutEnd);
        showErrorToast(`Too many failed attempts. Account locked for ${LOCKOUT_DURATION / 60000} minutes.`);
        return;
    }

    let errorMessage = 'Login failed. Please try again.';
    if (result && result.message) {
        errorMessage = result.message;
    } else if (status === 401) {
        errorMessage = 'Invalid credentials';
    } else if (status === 403) {
        errorMessage = 'Access denied. Admin privileges required.';
    }

    showErrorToast(errorMessage);
}

function clearLockout() {
    localStorage.removeItem('adminLoginAttempts');
    localStorage.removeItem('adminLoginLockoutEnd');
    loginAttempts = 0;
}

async function submitLogin() {
    if (isSubmitting) {
        return;
    }

    if (checkLockoutStatus()) {
        return;
    }

    if (!validateLoginForm()) {
        showErrorToast('Please correct the errors and try again.');
        return;
    }

    const loginButton = document.querySelector('button[type="submit"]');
    if (!loginButton) {
        console.error('Login button not found');
        return;
    }

    try {
        isSubmitting = true;

        loginButton.disabled = true;
        loadingSpinner.classList.remove('hidden');
        loginButton.classList.add('opacity-50');

        const loginData = collectLoginData();

        console.log('Attempting admin login for user:', loginData.username);
        
        const fullUrl = `${window.contextPath}/AdminLoginServlet`;
        console.log('Context path:', window.contextPath);
        console.log('Full request URL:', fullUrl);

        const response = await fetch(fullUrl, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify(loginData)
        });

        console.log('Login response status:', response.status);

        let result;
        try {
            result = await response.json();
        } catch (jsonError) {
            console.error('Failed to parse JSON response:', jsonError);
            throw new Error('Invalid server response format');
        }

        console.log('Login result:', result);

        if (response.ok && result.success) {
            localStorage.removeItem('adminLoginAttempts');
            localStorage.removeItem('adminLoginLockoutEnd');
            loginAttempts = 0;

            showSuccessToast('Login successful! Redirecting...');

            if (loginData.remember) {
                localStorage.setItem('rememberAdminUser', loginData.username);
            } else {
                localStorage.removeItem('rememberAdminUser');
            }

            setTimeout(() => {
                console.log('Processing redirect...');
                console.log('Redirect URL from response:', result.redirectUrl);
                if (result.redirectUrl) {
                    window.location.href = result.redirectUrl;
                } else {
                    // Fallback to default dashboard path
                    window.location.href = window.contextPath + '/admin/admin-dashboard.jsp';
                }
            }, 500);

        } else {
            handleLoginFailure(response.status, result);
        }

    } catch (error) {
        console.error('Login error:', error);

        if (error.message.includes('Failed to fetch')) {
            showErrorToast('Network error. Please check your connection and try again.');
        } else {
            showErrorToast(error.message || 'An error occurred during login. Please try again.');
        }

    } finally {
        isSubmitting = false;
        loginButton.disabled = false;
        loadingSpinner.classList.add('hidden');
        loginButton.classList.remove('opacity-50');
    }
}
