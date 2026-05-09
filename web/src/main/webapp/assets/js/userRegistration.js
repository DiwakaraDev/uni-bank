let currentStep = 1;
const totalSteps = 4;
let formData = {};

document.addEventListener('DOMContentLoaded', function() {
    initializeForm();
    loadBranches();
});

function initializeForm() {
    updateStepDisplay();
    setupFormValidation();
    setupEventListeners();
}

function setupEventListeners() {
    const confirmPasswordField = document.getElementById('confirmPassword');
    if (confirmPasswordField) {
        confirmPasswordField.addEventListener('blur', validatePasswordMatch);
    }

    const requiredFields = document.querySelectorAll('input[required], select[required]');
    requiredFields.forEach(field => {
        field.addEventListener('blur', function() {
            validateField(this);
        });
    });

    document.addEventListener('keydown', function(e) {
        if (e.key === 'Enter' && e.target.nodeName !== 'TEXTAREA') {
            e.preventDefault();
            if (currentStep < totalSteps) {
                changeStep(1);
            } else {
                submitRegistration();
            }
        }
    });
}

function changeStep(direction) {
    const currentStepElement = document.getElementById(`step${currentStep}`);

    if (direction > 0 && !validateCurrentStep()) {
        return;
    }

    currentStepElement.style.display = 'none';

    currentStep += direction;

    const newStepElement = document.getElementById(`step${currentStep}`);
    newStepElement.style.display = 'block';

    updateStepDisplay();
    updateProgressIndicator();
}

function updateStepDisplay() {
    const prevBtn = document.getElementById('prevBtn');
    const nextBtn = document.getElementById('nextBtn');
    const submitBtn = document.getElementById('submitBtn');

    if (prevBtn) {
        prevBtn.style.display = currentStep > 1 ? 'block' : 'none';
    }

    if (currentStep < totalSteps) {
        if (nextBtn) nextBtn.style.display = 'block';
        if (submitBtn) submitBtn.style.display = 'none';
    } else {
        if (nextBtn) nextBtn.style.display = 'none';
        if (submitBtn) submitBtn.style.display = 'block';
    }
}

function updateProgressIndicator() {
    for (let i = 1; i <= totalSteps; i++) {
        const indicator = document.querySelector(`[data-step="${i}"]`);
        if (!indicator) continue;

        const label = indicator.parentElement.querySelector('.step-label');
        const line = document.querySelector(`[data-line="${i}"]`);

        if (i < currentStep) {
            indicator.classList.add('completed');
            indicator.classList.remove('active');
            if (label) {
                label.classList.add('completed');
                label.classList.remove('active');
            }
            if (line) line.classList.add('completed');
        } else if (i === currentStep) {
            indicator.classList.add('active');
            indicator.classList.remove('completed');
            if (label) {
                label.classList.add('active');
                label.classList.remove('completed');
            }
        } else {
            indicator.classList.remove('active', 'completed');
            if (label) {
                label.classList.remove('active', 'completed');
            }
            if (line) line.classList.remove('completed');
        }
    }
}

function validateCurrentStep() {
    const currentStepElement = document.getElementById(`step${currentStep}`);
    if (!currentStepElement) return true;

    const requiredFields = currentStepElement.querySelectorAll('input[required], select[required]');
    let isValid = true;

    requiredFields.forEach(field => {
        if (!validateField(field)) {
            isValid = false;
        }
    });

    if (currentStep === 4) {
        if (!validatePasswordMatch()) {
            isValid = false;
        }

        const termsCheckbox = document.getElementById('terms');
        if (termsCheckbox && !termsCheckbox.checked) {
            showErrorToast('Please accept the Terms and Conditions');
            isValid = false;
        }
    }

    return isValid;
}

function validateField(field) {
    if (!field) return true;

    const value = field.value.trim();
    let isValid = true;
    let errorMessage = '';

    if (field.required && !value) {
        errorMessage = 'This field is required';
        isValid = false;
    }

    switch (field.id) {
        case 'email':
            if (value && !isValidEmail(value)) {
                errorMessage = 'Please enter a valid email address';
                isValid = false;
            }
            break;
        case 'phone':
            if (value && !isValidPhone(value)) {
                errorMessage = 'Please enter a valid phone number (e.g., 0712345678)';
                isValid = false;
            }
            break;
        case 'nationalId':
            if (value && !isValidNIC(value)) {
                errorMessage = 'Please enter a valid NIC number';
                isValid = false;
            }
            break;
        case 'initialDeposit':
            if (value && parseFloat(value) < 1000) {
                errorMessage = 'Minimum deposit amount is LKR 1,000';
                isValid = false;
            }
            break;
        case 'branchSelect':
            if (field.required && !value) {
                errorMessage = 'Please select a branch';
                isValid = false;
            }
            break;
        case 'username':
            if (value && value.length < 3) {
                errorMessage = 'Username must be at least 3 characters';
                isValid = false;
            }
            break;
        case 'password':
            if (value && value.length < 8) {
                errorMessage = 'Password must be at least 8 characters';
                isValid = false;
            }
            break;
    }

    displayFieldError(field, errorMessage);

    return isValid;
}

function validatePasswordMatch() {
    const password = document.getElementById('password');
    const confirmPassword = document.getElementById('confirmPassword');

    if (!password || !confirmPassword) return true;

    const passwordValue = password.value;
    const confirmPasswordValue = confirmPassword.value;

    if (passwordValue && confirmPasswordValue && passwordValue !== confirmPasswordValue) {
        displayFieldError(confirmPassword, 'Passwords do not match');
        return false;
    }

    displayFieldError(confirmPassword, '');
    return true;
}

function displayFieldError(field, message) {
    if (!field) return;

    const existingError = field.parentElement.querySelector('.field-error');
    if (existingError) {
        existingError.remove();
    }

    if (message) {
        field.classList.add('border-red-500');

        const errorElement = document.createElement('div');
        errorElement.className = 'field-error text-red-500 text-sm mt-1';
        errorElement.textContent = message;
        field.parentElement.appendChild(errorElement);
    } else {
        field.classList.remove('border-red-500');
    }
}

function isValidEmail(email) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
}

function isValidPhone(phone) {
    const phoneRegex = /^0[7][0-9]{8}$/;
    return phoneRegex.test(phone);
}

function isValidNIC(nic) {
    const oldNicRegex = /^[0-9]{9}[vVxX]$/;
    const newNicRegex = /^[0-9]{12}$/;
    return oldNicRegex.test(nic) || newNicRegex.test(nic);
}

async function loadBranches(location = null, retryCount = 0) {
    const branchSelect = document.getElementById('branchSelect');
    const branchError = document.getElementById('branchError');
    const maxRetries = 3;

    if (!branchSelect) {
        console.error('Branch select element not found');
        return;
    }

    try {
        branchSelect.innerHTML = '<option value="">Loading branches...</option>';
        if (branchError) {
            branchError.style.display = 'none';
        }

        let url = 'BranchServlet';
        if (location) {
            url += '?location=' + encodeURIComponent(location);
        }

        const response = await fetch(url, {
            method: 'GET',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            }
        });

        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }

        const data = await response.json();

        if (data.success && data.branches) {
            branchSelect.innerHTML = '<option value="">Select a branch</option>';

            data.branches.forEach(branch => {
                const option = document.createElement('option');
                option.value = branch.id;
                option.textContent = `${branch.name} - ${branch.location}`;
                option.setAttribute('data-address', branch.address || '');
                option.setAttribute('data-phone', branch.phone || '');
                branchSelect.appendChild(option);
            });

            // Show success message
            console.log(`Successfully loaded ${data.branches.length} branches`);
            if (data.branches.length === 0) {
                branchSelect.innerHTML = '<option value="">No branches found</option>';
                showWarningToast('No branches found for the specified location');
            }

        } else {
            throw new Error(data.message || 'Failed to load branches');
        }

    } catch (error) {
        console.error('Error loading branches:', error);

        if (retryCount < maxRetries) {
            console.log(`Retrying branch load (${retryCount + 1}/${maxRetries})...`);
            setTimeout(() => loadBranches(location, retryCount + 1), 1000 * (retryCount + 1));
            return;
        }

        branchSelect.innerHTML = '<option value="">Error loading branches</option>';
        if (branchError) {
            branchError.textContent = 'Unable to load branches. Please try again.';
            branchError.style.display = 'block';
        }
        showErrorToast('Failed to load branches. Please refresh the page.');
    }
}

function searchBranches() {
    const locationInput = document.getElementById('locationSearch');
    if (locationInput) {
        const location = locationInput.value.trim();
        loadBranches(location);
    }
}

function onBranchSelect() {
    const branchSelect = document.getElementById('branchSelect');
    if (!branchSelect) return;

    const selectedOption = branchSelect.options[branchSelect.selectedIndex];

    if (selectedOption && selectedOption.value) {
        const branchInfo = {
            id: selectedOption.value,
            name: selectedOption.textContent,
            address: selectedOption.getAttribute('data-address'),
            phone: selectedOption.getAttribute('data-phone')
        };

        console.log('Selected branch:', branchInfo);
    }
}

function collectFormData() {
    const formData = {};

    const getElementValue = (id) => {
        const element = document.getElementById(id);
        return element ? element.value.trim() : '';
    };

    const getElementChecked = (id) => {
        const element = document.getElementById(id);
        return element ? element.checked : false;
    };

    formData.firstName = getElementValue('firstName');
    formData.lastName = getElementValue('lastName');
    formData.email = getElementValue('email');
    formData.phone = getElementValue('phone');
    formData.dateOfBirth = getElementValue('dateOfBirth');
    formData.nationalId = getElementValue('nationalId');

    formData.addressLine1 = getElementValue('addressLine1');
    formData.addressLine2 = getElementValue('addressLine2');
    formData.zipCode = getElementValue('zipCode');

    formData.accountType = getElementValue('accountType').toUpperCase();
    formData.initialDeposit = parseFloat(getElementValue('initialDeposit')) || 0;
    formData.branchId = parseInt(getElementValue('branchSelect')) || null;
    formData.occupation = getElementValue('occupation');
    formData.monthlyIncome = getElementValue('monthlyIncome').replace('-', '_').toUpperCase();

    formData.username = getElementValue('username');
    formData.password = document.getElementById('password') ? document.getElementById('password').value : '';
    formData.securityQuestion = getElementValue('securityQuestion');
    formData.securityAnswer = getElementValue('securityAnswer');

    formData.termsAccepted = getElementChecked('terms');
    formData.marketingOptIn = getElementChecked('marketing');

    return formData;
}

async function submitRegistration() {
    if (!validateCurrentStep()) {
        return;
    }

    const submitBtn = document.getElementById('submitBtn');
    if (!submitBtn) {
        console.error('Submit button not found');
        return;
    }

    const originalText = submitBtn.textContent;

    try {
        submitBtn.disabled = true;
        submitBtn.textContent = 'Submitting...';
        submitBtn.classList.add('opacity-50');

        const formData = collectFormData();

        console.log('Form Data:', formData);

        if (!formData.firstName || !formData.lastName || !formData.email || !formData.username || !formData.password) {
            throw new Error('Please fill in all required fields');
        }

        if (!formData.termsAccepted) {
            throw new Error('Please accept the Terms and Conditions');
        }

        const response = await fetch('UserRegistrationServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify(formData)
        });

        console.log('Response status:', response.status);
        if (!response.ok) {
            const errorText = await response.text();
            console.error('Server error:', errorText);
            throw new Error(`HTTP error! status: ${response.status}`);
        }

        const result = await response.json();
        console.log('Registration result:', result);

        if (result.success) {
            showSuccessToast('Registration successful! Please check your email for confirmation.');

            setTimeout(() => {
                window.location.href = result.redirectUrl || 'login.jsp';
            }, 2000);

        } else {
            if (result.errors) {
                displayValidationErrors(result.errors);
            }

            showErrorToast(result.message || 'Registration failed. Please try again.');
        }

    } catch (error) {
        console.error('Registration error:', error);
        showErrorToast('An error occurred. Please try again later.');

    } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = originalText;
        submitBtn.classList.remove('opacity-50');
    }
}

function displayValidationErrors(errors) {
    document.querySelectorAll('.field-error').forEach(error => error.remove());

    Object.keys(errors).forEach(fieldName => {
        const field = document.getElementById(fieldName);
        if (field) {
            displayFieldError(field, errors[fieldName]);

            const stepElement = field.closest('.form-step');
            if (stepElement) {
                const stepNumber = parseInt(stepElement.id.replace('step', ''));
                if (stepNumber < currentStep) {
                    // Navigate to error step
                    currentStep = stepNumber;
                    document.querySelectorAll('.form-step').forEach(step => {
                        step.style.display = 'none';
                    });
                    stepElement.style.display = 'block';
                    updateStepDisplay();
                    updateProgressIndicator();
                }
            }
        }
    });
}

function showToast(message, type = 'info') {
    if (typeof Toastify !== 'undefined') {
        const backgroundColor = {
            'success': '#10b981',
            'error': '#ef4444',
            'warning': '#f59e0b',
            'info': '#3b82f6'
        }[type] || '#3b82f6';

        Toastify({
            text: message,
            duration: 5000,
            gravity: 'top',
            position: 'right',
            style: {
                background: backgroundColor,
                borderRadius: '8px',
                padding: '12px 16px'
            },
            stopOnFocus: true
        }).showToast();
    } else {
        alert(message);
    }
}

function setupFormValidation() {
    const emailField = document.getElementById('email');
    const phoneField = document.getElementById('phone');
    const nicField = document.getElementById('nationalId');

    emailField?.addEventListener('input', function() {
        if (this.value) {
            validateField(this);
        }
    });

    phoneField?.addEventListener('input', function() {
        if (this.value) {
            validateField(this);
        }
    });

    nicField?.addEventListener('input', function() {
        if (this.value) {
            validateField(this);
        }
    });
}

window.changeStep = changeStep;
window.submitRegistration = submitRegistration;
window.loadBranches = loadBranches;
window.searchBranches = searchBranches;
window.onBranchSelect = onBranchSelect;
