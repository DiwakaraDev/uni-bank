
function handleAdminLogout() {
    showConfirmationToast(
        "Are you sure you want to logout?",
        () => {
            showLoadingToast("Logging out...");

            fetch(`${window.contextPath}/logout`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                credentials: 'same-origin'
            })
            .then(response => {
                if (!response.ok) {
                    throw new Error(`HTTP error! status: ${response.status}`);
                }
                const contentType = response.headers.get("content-type");
                if (contentType && contentType.indexOf("application/json") !== -1) {
                    return response.json();
                } else {
                    return { success: true, message: "Logout successful" };
                }
            })
            .then(data => {
                if (data.success) {
                    showSuccessToast("Logout successful!");
                    
                    setTimeout(() => {
                        window.location.href = `${window.contextPath}/admin/admin-login.jsp`;
                    }, 1000);
                } else {
                    showErrorToast("Logout failed: " + (data.message || "Unknown error"));
                }
            })
            .catch(error => {
                console.error('Logout error:', error);
                showErrorToast("An error occurred during logout. Please try again.");
                
                if (error.message.includes("401") || error.message.includes("403")) {
                    setTimeout(() => {
                        window.location.href = `${window.contextPath}/admin/admin-login.jsp`;
                    }, 2000);
                }
            });
        },
        () => {
            showInfoToast("Logout cancelled");
        }
    );
}

document.addEventListener('DOMContentLoaded', () => {
    const logoutBtn = document.getElementById('adminLogoutBtn');
    if (logoutBtn && !logoutBtn.hasAttribute('data-logout-initialized')) {
        logoutBtn.setAttribute('data-logout-initialized', 'true');
        logoutBtn.addEventListener('click', (e) => {
            e.preventDefault();
            handleAdminLogout();
        });
    }
}); 