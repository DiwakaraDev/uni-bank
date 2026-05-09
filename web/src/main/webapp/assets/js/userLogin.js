let loginAttempts = 0;
const maxLoginAttempts = 3;
const lockoutDuration = 15 * 60 * 1000;
let isSubmitting = false;

document.addEventListener('DOMContentLoaded', function() {
    initializeLoginForm();
    checkLockoutStatus();
});

function initializeLoginForm() {
    setupLoginValidation();
    setupLoginEventListeners();
    setupFormSubmission();
}

function setupLoginEventListeners() {
    const usernameField = document.getElementById('username');
    const passwordField = document.getElementById('password');

    if (usernameField) {
        usernameField.addEventListener('blur', function() {
            validateLoginField(this);
        });
        usernameField.addEventListener('input', function() {
            clearFieldError(this);
        });
    }

    if (passwordField) {
        passwordField.addEventListener('blur', function() {
            validateLoginField(this);
        });
        passwordField.addEventListener('input', function() {
            clearFieldError(this);
        });
    }

    document.addEventListener('keydown', function(e) {
        if (e.key === 'Enter' && (e.target.id === 'username' || e.target.id === 'password') && !isSubmitting) {
            e.preventDefault();
            submitLogin();
        }
    });

    [usernameField, passwordField].forEach(field => {
        if (field) {
            field.addEventListener('input', function() {
                const lockoutMessage = document.getElementById('lockoutMessage');
                if (lockoutMessage) {
                    lockoutMessage.remove();
                }
            });
        }
    });
}

function setupFormSubmission() {
    const loginForm = document.getElementById('loginForm');
    if (loginForm) {
        loginForm.addEventListener('submit', function(e) {
            e.preventDefault();
            if (!isSubmitting) {
                submitLogin();
            }
        });
    }

    const loginButton = document.querySelector('button[type="submit"], button:not([type])');
    if (loginButton) {
        loginButton.addEventListener('click', function(e) {
            e.preventDefault();
            if (!isSubmitting) {
                submitLogin();
            }
        });
    }
}

function validateLoginField(field) {
    if (!field) return true;

    const value = field.value.trim();
    let isValid = true;
    let errorMessage = '';

    if (!value) {
        errorMessage = 'This field is required';
        isValid = false;
    } else {
        switch (field.id) {
            case 'username':
                if (value.length < 3) {
                    errorMessage = 'Username must be at least 3 characters';
                    isValid = false;
                } else if (value.includes('@')) {
                    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                    if (!emailRegex.test(value)) {
                        errorMessage = 'Please enter a valid email address';
                        isValid = false;
                    }
                } else {
                    if (!/^[a-zA-Z0-9_-]+$/.test(value)) {
                        errorMessage = 'Username can only contain letters, numbers, hyphens, and underscores';
                        isValid = false;
                    }
                }
                break;
            case 'password':
                if (value.length < 8) {
                    errorMessage = 'Password must be at least 8 characters';
                    isValid = false;
                }
                break;
        }
    }

    displayLoginFieldError(field, errorMessage);
    return isValid;
}

function displayLoginFieldError(field, message) {
    if (!field) return;

    clearFieldError(field);

    if (message) {
        field.classList.add('border-red-500', 'ring-red-500');
        field.classList.remove('border-gray-300');

        const errorElement = document.createElement('div');
        errorElement.className = 'login-field-error text-red-500 text-sm mt-1';
        errorElement.textContent = message;
        field.parentElement.appendChild(errorElement);
    }
}

function clearFieldError(field) {
    if (!field) return;

    field.classList.remove('border-red-500', 'ring-red-500');
    field.classList.add('border-gray-300');

    const existingError = field.parentElement.querySelector('.login-field-error');
    if (existingError) {
        existingError.remove();
    }
}

function validateLoginForm() {
    const usernameField = document.getElementById('username');
    const passwordField = document.getElementById('password');

    let isValid = true;

    if (!validateLoginField(usernameField)) {
        isValid = false;
    }

    if (!validateLoginField(passwordField)) {
        isValid = false;
    }

    return isValid;
}

function collectLoginData() {
    const getElementValue = (id) => {
        const element = document.getElementById(id);
        return element ? element.value.trim() : '';
    };

    const getElementChecked = (id) => {
        const element = document.getElementById(id);
        return element ? element.checked : false;
    };

    return {
        username: getElementValue('username'),
        password: document.getElementById('password') ? document.getElementById('password').value : '',
        remember: getElementChecked('remember')
    };
}

async function submitLogin() {
    if (isSubmitting) {
        return;
    }

    if (checkLockoutStatus()) {
        showErrorToast('Account is temporarily locked. Please try again later.');
        return;
    }

    if (!validateLoginForm()) {
        showErrorToast('Please correct the errors and try again.');
        return;
    }

    const loginButton = document.querySelector('button[type="submit"], button:not([type])');
    if (!loginButton) {
        console.error('Login button not found');
        return;
    }

    const originalText = loginButton.textContent;

    try {
        isSubmitting = true;

        loginButton.disabled = true;
        loginButton.textContent = 'Signing In...';
        loginButton.classList.add('opacity-50');

        const loginData = collectLoginData();

        if (!loginData.username || !loginData.password) {
            throw new Error('Please enter both username and password');
        }

        console.log('Attempting login for user:', loginData.username);

        const response = await fetch('UserLoginServlet', {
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
            localStorage.removeItem('loginAttempts');
            localStorage.removeItem('loginLockoutEnd');
            loginAttempts = 0;

            showSuccessToast('Login successful! Redirecting...');

            if (loginData.remember) {
                localStorage.setItem('rememberUser', loginData.username);
            }

            setTimeout(() => {
                console.log('Processing redirect...');
                window.location.href = 'dashboard.jsp';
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
        loginButton.textContent = originalText;
        loginButton.classList.remove('opacity-50');
    }
}

function handleLoginFailure(status, result) {
    let errorMessage = 'Login failed. Please try again.';

    if (status === 401) {
        errorMessage = 'Invalid username or password. Please try again.';
    } else if (status === 403) {
        errorMessage = 'Account access is not enabled';
    } else if (status === 423) {
        errorMessage = 'Account is temporarily locked. Please try again later.';
    } else if (result && result.message) {
        errorMessage = result.message;
    }

    if (result && result.errorCode) {
        switch (result.errorCode) {
            case 'ACCOUNT_ACCESS_DISABLED':
            case 'ACCOUNT_NOT_ACTIVE':
            case 'ACCOUNT_NOT_APPROVED':
                errorMessage = 'Account access is not enabled';
                break;
            case 'INVALID_CREDENTIALS':
                errorMessage = 'Invalid username or password. Please try again.';
                break;
        }
    }

    if (status === 401 && result && result.errorCode === 'INVALID_CREDENTIALS') {
        loginAttempts++;
        localStorage.setItem('loginAttempts', loginAttempts.toString());

        if (loginAttempts >= maxLoginAttempts) {
            const lockoutEndTime = Date.now() + lockoutDuration;
            localStorage.setItem('loginLockoutEnd', lockoutEndTime.toString());

            errorMessage = `Too many failed attempts. Account locked for ${lockoutDuration / 60000} minutes.`;
            showLockoutMessage();
        } else {
            errorMessage += ` (${maxLoginAttempts - loginAttempts} attempts remaining)`;
        }
    }

    showErrorToast(errorMessage);
}


function checkLockoutStatus() {
    const lockoutEndTime = localStorage.getItem('loginLockoutEnd');
    const storedAttempts = localStorage.getItem('loginAttempts');

    if (lockoutEndTime && storedAttempts) {
        const lockoutEnd = parseInt(lockoutEndTime);
        const currentTime = Date.now();
        loginAttempts = parseInt(storedAttempts);

        if (currentTime < lockoutEnd) {
            const remainingTime = Math.ceil((lockoutEnd - currentTime) / 60000);
            showLockoutMessage(remainingTime);
            return true;
        } else {
            localStorage.removeItem('loginLockoutEnd');
            localStorage.removeItem('loginAttempts');
            loginAttempts = 0;
            hideLockoutMessage();
        }
    }

    return false;
}

function showLockoutMessage(remainingMinutes) {
    const existingMessage = document.getElementById('lockoutMessage');
    if (existingMessage) {
        existingMessage.remove();
    }

    const lockoutMessage = document.createElement('div');
    lockoutMessage.id = 'lockoutMessage';
    lockoutMessage.className = 'bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4';

    const minutes = remainingMinutes || Math.ceil((parseInt(localStorage.getItem('loginLockoutEnd')) - Date.now()) / 60000);
    lockoutMessage.innerHTML = `
        <strong>Account Locked!</strong> Too many failed login attempts. 
        Please try again in ${minutes} minute(s).
    `;

    const form = document.getElementById('loginForm') || document.querySelector('form');
    if (form) {
        form.insertBefore(lockoutMessage, form.firstChild);
    }

    const usernameField = document.getElementById('username');
    const passwordField = document.getElementById('password');
    const loginButton = document.querySelector('button[type="submit"], button:not([type])');

    if (usernameField) usernameField.disabled = true;
    if (passwordField) passwordField.disabled = true;
    if (loginButton) loginButton.disabled = true;
}

function hideLockoutMessage() {
    const lockoutMessage = document.getElementById('lockoutMessage');
    if (lockoutMessage) {
        lockoutMessage.remove();
    }

    const usernameField = document.getElementById('username');
    const passwordField = document.getElementById('password');
    const loginButton = document.querySelector('button[type="submit"], button:not([type])');

    if (usernameField) usernameField.disabled = false;
    if (passwordField) passwordField.disabled = false;
    if (loginButton) loginButton.disabled = false;
}

function setupLoginValidation() {
    const storedAttempts = localStorage.getItem('loginAttempts');
    if (storedAttempts) {
        loginAttempts = parseInt(storedAttempts);
    }

    const rememberUser = localStorage.getItem('rememberUser');
    if (rememberUser) {
        const usernameField = document.getElementById('username');
        if (usernameField) {
            usernameField.value = rememberUser;
        }
    }
}

document.addEventListener('DOMContentLoaded', function() {
    checkLockoutStatus();

    const lockoutEndTime = localStorage.getItem('loginLockoutEnd');
    if (lockoutEndTime) {
        const updateCountdown = setInterval(() => {
            const remaining = parseInt(lockoutEndTime) - Date.now();
            if (remaining <= 0) {
                clearInterval(updateCountdown);
                hideLockoutMessage();
                localStorage.removeItem('loginLockoutEnd');
                localStorage.removeItem('loginAttempts');
                loginAttempts = 0;
            } else {
                const minutes = Math.ceil(remaining / 60000);
                const lockoutMessage = document.getElementById('lockoutMessage');
                if (lockoutMessage) {
                    lockoutMessage.innerHTML = `
                        <strong>Account Locked!</strong> Too many failed login attempts. 
                        Please try again in ${minutes} minute(s).
                    `;
                }
            }
        }, 1000);
    }
});
