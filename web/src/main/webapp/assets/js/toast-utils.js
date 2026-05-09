
const TOAST_CONFIG = {
    duration: 5000,
    close: true,
    gravity: "top",
    position: "right",
    stopOnFocus: true,
    className: "uni-bank-toast",
    escapeMarkup: false,
    offset: {
        x: 15,
        y: 15
    },
    style: {
        minWidth: "300px",
        maxWidth: "500px",
        borderRadius: "16px",
        fontSize: "14px",
        fontWeight: "500",
        fontFamily: "system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif",
        border: "1px solid rgba(255, 255, 255, 0.1)",
        backdropFilter: "blur(10px)",
        WebkitBackdropFilter: "blur(10px)",
        boxShadow: "0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04)"
    }
};

function showSuccessToast(message, duration = 5000) {
    Toastify({
        ...TOAST_CONFIG,
        text: `<div class="toast-content">
                <svg class="toast-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                </svg>
                <span class="toast-message">${message}</span>
               </div>`,
        duration: duration,
        style: {
            ...TOAST_CONFIG.style,
            background: "linear-gradient(145deg, rgba(0, 176, 155, 0.95) 0%, rgba(150, 201, 61, 0.95) 100%)",
            color: "#ffffff"
        }
    }).showToast();
}

function showErrorToast(message, duration = 6000) {
    Toastify({
        ...TOAST_CONFIG,
        text: `<div class="toast-content">
                <svg class="toast-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                </svg>
                <span class="toast-message">${message}</span>
               </div>`,
        duration: duration,
        style: {
            ...TOAST_CONFIG.style,
            background: "linear-gradient(145deg, rgba(239, 68, 68, 0.95) 0%, rgba(153, 27, 27, 0.95) 100%)",
            color: "#ffffff"
        }
    }).showToast();
}

function showInfoToast(message, duration = 4000) {
    Toastify({
        ...TOAST_CONFIG,
        text: `<div class="toast-content">
                <svg class="toast-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                </svg>
                <span class="toast-message">${message}</span>
               </div>`,
        duration: duration,
        style: {
            ...TOAST_CONFIG.style,
            background: "linear-gradient(145deg, rgba(59, 130, 246, 0.95) 0%, rgba(37, 99, 235, 0.95) 100%)",
            color: "#ffffff"
        }
    }).showToast();
}

function showWarningToast(message, duration = 5000) {
    Toastify({
        ...TOAST_CONFIG,
        text: `<div class="toast-content">
                <svg class="toast-icon" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z"></path>
                </svg>
                <span class="toast-message">${message}</span>
               </div>`,
        duration: duration,
        style: {
            ...TOAST_CONFIG.style,
            background: "linear-gradient(145deg, rgba(245, 158, 11, 0.95) 0%, rgba(234, 88, 12, 0.95) 100%)",
            color: "#ffffff"
        }
    }).showToast();
}

function showLoadingToast(message, duration = 3000) {
    Toastify({
        ...TOAST_CONFIG,
        text: `<div class="toast-content">
                <div class="toast-spinner"></div>
                <span class="toast-message">${message}</span>
               </div>`,
        duration: duration,
        style: {
            ...TOAST_CONFIG.style,
            background: "linear-gradient(145deg, rgba(255, 255, 255, 0.95) 0%, rgba(243, 244, 246, 0.95) 100%)",
            color: "#1f2937"
        }
    }).showToast();
}

function showConfirmationToast(message, onConfirm, onCancel = null, options = {}) {
    const confirmId = 'toast-confirm-' + Date.now();
    const cancelId = 'toast-cancel-' + Date.now();
    
    const toast = Toastify({
        ...TOAST_CONFIG,
        duration: -1, // Stay until action
        close: false,
        className: 'uni-bank-toast confirmation-toast',
        text: `
            <div class="toast-confirmation">
                <div class="toast-confirmation-message">${message}</div>
                <div class="toast-confirmation-buttons">
                    <button id="${confirmId}" class="toast-btn toast-btn-confirm">Confirm</button>
                    <button id="${cancelId}" class="toast-btn toast-btn-cancel">Cancel</button>
                </div>
            </div>
        `,
        style: {
            ...TOAST_CONFIG.style,
            background: "linear-gradient(145deg, rgba(255, 255, 255, 0.98) 0%, rgba(243, 244, 246, 0.98) 100%)",
            color: "#1f2937"
        }
    });

    // Show the toast
    toast.showToast();

    // Add event listeners after the toast is shown
    setTimeout(() => {
        const confirmButton = document.getElementById(confirmId);
        const cancelButton = document.getElementById(cancelId);

        if (confirmButton) {
            confirmButton.addEventListener('click', function() {
                toast.hideToast();
                if (typeof onConfirm === 'function') {
                    onConfirm();
                }
            });
        }

        if (cancelButton) {
            cancelButton.addEventListener('click', function() {
                toast.hideToast();
                if (typeof onCancel === 'function') {
                    onCancel();
                }
            });
        }
    }, 100);

    return toast;
}

function handleConfirmationToastAction(action, toast, onConfirm, onCancel) {
    if (action === 'confirm' && typeof onConfirm === 'function') {
        onConfirm();
    } else if (action === 'cancel' && typeof onCancel === 'function') {
        onCancel();
    }
    toast.hideToast();
}

// Add CSS for enhanced toast styling
const style = document.createElement('style');
style.textContent = `
    /* Toast Content Layout */
    .toast-content {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 12px 16px;
    }
    
    .toast-icon {
        width: 24px;
        height: 24px;
        flex-shrink: 0;
    }
    
    .toast-message {
        flex: 1;
        line-height: 1.5;
        font-size: 14px;
    }
    
    /* Loading Spinner */
    .toast-spinner {
        width: 24px;
        height: 24px;
        border: 3px solid rgba(31, 41, 55, 0.2);
        border-radius: 50%;
        border-top-color: #1f2937;
        animation: toast-spin 1s linear infinite;
    }
    
    @keyframes toast-spin {
        to { transform: rotate(360deg); }
    }
    
    /* Confirmation Toast */
    .toast-confirmation {
        padding: 16px;
    }
    
    .toast-confirmation-message {
        margin-bottom: 16px;
        font-size: 14px;
        line-height: 1.5;
    }
    
    .toast-confirmation-buttons {
        display: flex;
        gap: 8px;
        justify-content: flex-end;
    }
    
    .toast-btn {
        padding: 8px 16px;
        border-radius: 8px;
        font-size: 14px;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.2s ease;
        border: none;
        outline: none;
    }
    
    .toast-btn-confirm {
        background: #2563eb;
        color: white;
    }
    
    .toast-btn-confirm:hover {
        background: #1d4ed8;
    }
    
    .toast-btn-cancel {
        background: #e5e7eb;
        color: #374151;
    }
    
    .toast-btn-cancel:hover {
        background: #d1d5db;
    }
    
    /* Toast Animation */
    .uni-bank-toast {
        animation: toast-slide-in 0.3s ease forwards;
    }
    
    @keyframes toast-slide-in {
        from {
            transform: translateX(100%);
            opacity: 0;
        }
        to {
            transform: translateX(0);
            opacity: 1;
        }
    }
    
    /* Toast Container */
    .toastify {
        box-shadow: none !important;
    }
    
    /* Toast Close Button */
    .toast-close {
        opacity: 0.5;
        padding: 0;
        margin-left: 8px;
        transition: opacity 0.2s ease;
    }
    
    .toast-close:hover {
        opacity: 1;
    }

    /* Confirmation Toast Specific Styles */
    .confirmation-toast {
        min-width: 320px !important;
    }
    
    .toast-confirmation {
        padding: 16px;
        width: 100%;
    }
    
    .toast-confirmation-message {
        margin-bottom: 16px;
        font-size: 14px;
        line-height: 1.5;
        color: #1f2937;
        text-align: center;
    }
    
    .toast-confirmation-buttons {
        display: flex;
        gap: 8px;
        justify-content: center;
    }
    
    .toast-btn {
        padding: 8px 16px;
        border-radius: 8px;
        font-size: 14px;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.2s ease;
        border: none;
        outline: none;
    }
    
    .toast-btn-confirm {
        background: #2563eb;
        color: white;
    }
    
    .toast-btn-confirm:hover {
        background: #1d4ed8;
        transform: translateY(-1px);
    }
    
    .toast-btn-cancel {
        background: #e5e7eb;
        color: #374151;
    }
    
    .toast-btn-cancel:hover {
        background: #d1d5db;
        transform: translateY(-1px);
    }
`;

document.head.appendChild(style);

// Backward compatibility functions
const showSuccessMessage = showSuccessToast;
const showErrorMessage = showErrorToast;
const showInfoMessage = showInfoToast;
const showWarningMessage = showWarningToast;
