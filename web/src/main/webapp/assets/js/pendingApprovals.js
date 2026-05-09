// DOM Elements
const searchInput = document.getElementById('search-input');
const statusFilter = document.getElementById('status-filter');
const refreshBtn = document.getElementById('refresh-btn');
const pendingUsersTable = document.getElementById('pending-users-table');
const loadingState = document.getElementById('loading-state');
const emptyState = document.getElementById('empty-state');
const userDetailsModal = document.getElementById('user-details-modal');
const userDetailsContent = document.getElementById('user-details-content');

let currentUserId = null;

function formatDate(dateString) {
    if (!dateString) return 'N/A';
    try {
        let date;
        if (dateString.includes('T')) {
            date = new Date(dateString);
        } else {
            const datePart = dateString.split('T')[0];
            date = new Date(datePart);
        }
        
        if (isNaN(date.getTime())) return 'Invalid Date';
        
        if (dateString.includes('T')) {
            return new Intl.DateTimeFormat('en-US', {
                year: 'numeric',
                month: 'short',
                day: 'numeric',
                hour: '2-digit',
                minute: '2-digit',
                hour12: true
            }).format(date);
        } else {
            return new Intl.DateTimeFormat('en-US', {
                year: 'numeric',
                month: 'short',
                day: 'numeric'
            }).format(date);
        }
    } catch (error) {
        console.error('Error formatting date:', error, 'for date string:', dateString);
        return 'N/A';
    }
}

function getStatusClass(status) {
    switch (status) {
        case 'PENDING':
            return 'bg-yellow-100 text-yellow-800';
        case 'ACTIVE':
            return 'bg-green-100 text-green-800';
        case 'SUSPENDED':
            return 'bg-red-100 text-red-800';
        case 'DEACTIVATED':
            return 'bg-gray-100 text-gray-800';
        default:
            return 'bg-gray-100 text-gray-800';
    }
}

document.addEventListener('DOMContentLoaded', () => {
    initializeEventListeners();
    loadPendingUsers();
});

function initializeEventListeners() {
    searchInput.addEventListener('input', debounce(() => {
        loadPendingUsers();
    }, 300));

    statusFilter.addEventListener('change', () => {
        loadPendingUsers();
    });

    refreshBtn.addEventListener('click', () => {
        loadPendingUsers();
    });

    document.querySelectorAll('.modal-close').forEach(button => {
        button.addEventListener('click', () => {
            userDetailsModal.classList.add('hidden');
            window.location.reload();
        });
    });

    userDetailsModal.addEventListener('click', (e) => {
        if (e.target === userDetailsModal) {
            userDetailsModal.classList.add('hidden');
            window.location.reload();
        }
    });

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && !userDetailsModal.classList.contains('hidden')) {
            userDetailsModal.classList.add('hidden');
            window.location.reload();
        }
    });
}

async function loadPendingUsers() {
    try {
        showLoading(true);
        
        const searchTerm = searchInput.value.trim();
        const status = statusFilter.value;
        
        const response = await fetch(`${window.contextPath}/api/admin/pending-users?search=${encodeURIComponent(searchTerm)}&status=${encodeURIComponent(status)}`);
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        
        if (data.success) {
            renderUsersTable(data.data);
        } else {
            showErrorToast(data.message || 'Failed to load users');
        }
    } catch (error) {
        console.error('Error loading pending users:', error);
        showErrorToast('Failed to load users. Please try again.');
    } finally {
        showLoading(false);
    }
}

function renderUsersTable(users) {
    if (!users || users.length === 0) {
        pendingUsersTable.innerHTML = '';
        emptyState.classList.remove('hidden');
        return;
    }

    emptyState.classList.add('hidden');
    pendingUsersTable.innerHTML = users.map(user => `
        <tr class="bg-white border-b hover:bg-gray-50">
            <td class="px-6 py-4 font-medium text-gray-900">
                ${user.firstName} ${user.lastName}
            </td>
            <td class="px-6 py-4">${user.email}</td>
            <td class="px-6 py-4">${user.phone}</td>
            <td class="px-6 py-4">${formatDate(user.createdAt)}</td>
            <td class="px-6 py-4">
                <span class="px-2 py-1 rounded-full text-xs font-medium ${getStatusClass(user.status)}">
                    ${user.status}
                </span>
            </td>
            <td class="px-6 py-4">
                <button onclick="viewUserDetails('${user.id}')" 
                        class="text-blue-600 hover:text-blue-900">
                    View Details
                </button>
            </td>
        </tr>
    `).join('');
}

async function viewUserDetails(userId) {
    try {
        showLoading(true);
        
        const response = await fetch(`${window.contextPath}/api/admin/users/${userId}`);
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        
        if (data.success) {
            currentUserId = userId;
            renderUserDetails(data.data);
            userDetailsModal.classList.remove('hidden');
        } else {
            showErrorToast(data.message || 'Failed to load user details');
        }
    } catch (error) {
        console.error('Error loading user details:', error);
        showErrorToast('Failed to load user details. Please try again.');
    } finally {
        showLoading(false);
    }
}

function renderUserDetails(user) {
    userDetailsContent.innerHTML = `
        <div class="space-y-8">
            <!-- Personal Information Section -->
            <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4 flex items-center">
                    <i class="fas fa-user-circle mr-2 text-blue-500"></i>
                    Personal Information
                </h4>
                <div class="grid grid-cols-2 gap-6 bg-gray-50 p-6 rounded-lg">
                    <div>
                        <p class="text-sm font-medium text-gray-500">Full Name</p>
                        <p class="mt-1 text-base text-gray-900">${user.firstName} ${user.lastName}</p>
                    </div>
                    <div>
                        <p class="text-sm font-medium text-gray-500">Email</p>
                        <p class="mt-1 text-base text-gray-900 flex items-center">
                            <i class="fas fa-envelope mr-2 text-gray-400"></i>
                            ${user.email}
                        </p>
                    </div>
                    <div>
                        <p class="text-sm font-medium text-gray-500">Phone</p>
                        <p class="mt-1 text-base text-gray-900 flex items-center">
                            <i class="fas fa-phone mr-2 text-gray-400"></i>
                            ${user.phone}
                        </p>
                    </div>
                    <div>
                        <p class="text-sm font-medium text-gray-500">National ID</p>
                        <p class="mt-1 text-base text-gray-900 flex items-center">
                            <i class="fas fa-id-card mr-2 text-gray-400"></i>
                            ${user.nationalId}
                        </p>
                    </div>
                </div>
            </div>

            <!-- Additional Details Section -->
            <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4 flex items-center">
                    <i class="fas fa-info-circle mr-2 text-blue-500"></i>
                    Additional Details
                </h4>
                <div class="grid grid-cols-2 gap-6 bg-gray-50 p-6 rounded-lg">
                    <div>
                        <p class="text-sm font-medium text-gray-500">Date of Birth</p>
                        <p class="mt-1 text-base text-gray-900 flex items-center">
                            <i class="fas fa-calendar mr-2 text-gray-400"></i>
                            ${formatDate(user.dateOfBirth)}
                        </p>
                    </div>
                    <div>
                        <p class="text-sm font-medium text-gray-500">Registration Date</p>
                        <p class="mt-1 text-base text-gray-900 flex items-center">
                            <i class="fas fa-clock mr-2 text-gray-400"></i>
                            ${formatDate(user.createdAt)}
                        </p>
                    </div>
                </div>
            </div>

            <!-- Address Section -->
            <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4 flex items-center">
                    <i class="fas fa-map-marker-alt mr-2 text-blue-500"></i>
                    Address Information
                </h4>
                <div class="bg-gray-50 p-6 rounded-lg">
                    <div class="space-y-2">
                        <p class="text-base text-gray-900">${user.addressLine1}</p>
                        ${user.addressLine2 ? `<p class="text-base text-gray-900">${user.addressLine2}</p>` : ''}
                        <p class="text-base text-gray-900">${user.zipCode}</p>
                    </div>
                </div>
            </div>

            <!-- Status Section -->
            <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4 flex items-center">
                    <i class="fas fa-user-shield mr-2 text-blue-500"></i>
                    Account Status
                </h4>
                <div class="bg-gray-50 p-6 rounded-lg space-y-6">
                    <div>
                        <p class="text-sm font-medium text-gray-500 mb-2">Current Status</p>
                        <span class="px-4 py-2 rounded-full text-sm font-medium ${getStatusClass(user.status)} inline-flex items-center">
                            <i class="fas fa-circle text-xs mr-2"></i>
                            ${user.status}
                        </span>
                    </div>
                    
                    <div class="space-y-4">
                        <p class="text-sm font-medium text-gray-500">Change Status</p>
                        <div class="flex items-center space-x-4">
                            <select id="status-change" 
                                    class="flex-1 bg-white border border-gray-300 text-gray-900 text-sm rounded-lg focus:ring-blue-500 focus:border-blue-500 p-2.5">
                                <option value="">Select new status</option>
                                <option value="PENDING">Pending</option>
                                <option value="ACTIVE">Active</option>
                                <option value="SUSPENDED">Suspended</option>
                                <option value="DEACTIVATED">Deactivated</option>
                            </select>
                            <button onclick="changeUserStatus('${user.id}')" 
                                    class="px-6 py-2.5 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors duration-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500 inline-flex items-center">
                                <i class="fas fa-check mr-2"></i>
                                Update Status
                            </button>
                        </div>
                        
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-2">Reason for Change (Optional)</p>
                            <textarea id="status-change-reason" 
                                    class="w-full p-3 border border-gray-300 rounded-lg focus:ring-blue-500 focus:border-blue-500 text-sm"
                                    rows="3"
                                    placeholder="Enter reason for status change..."></textarea>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    `;
}

async function changeUserStatus(userId) {
    const statusSelect = document.getElementById('status-change');
    const reasonTextarea = document.getElementById('status-change-reason');
    
    const newStatus = statusSelect.value;
    const reason = reasonTextarea.value.trim();
    
    if (!newStatus) {
        showErrorToast('Please select a new status');
        return;
    }
    
    try {
        const response = await fetch(`${window.contextPath}/api/admin/pending-users`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                userId: userId,
                status: newStatus,
                reason: reason
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            showSuccessToast(data.message || 'Status updated successfully');
            userDetailsModal.classList.add('hidden');
            // Reload the page after successful status update
            window.location.reload();
        } else {
            showErrorToast(data.message || 'Failed to update status');
        }
    } catch (error) {
        console.error('Error updating user status:', error);
        showErrorToast('Failed to update status. Please try again.');
    }
}

function showLoading(show) {
    loadingState.classList.toggle('hidden', !show);
    if (show) {
        pendingUsersTable.innerHTML = '';
        emptyState.classList.add('hidden');
    }
}

function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            clearTimeout(timeout);
            func(...args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
} 