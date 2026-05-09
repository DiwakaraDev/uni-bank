const searchInput = document.getElementById('search-input');
const statusFilter = document.getElementById('status-filter');
const refreshBtn = document.getElementById('refresh-btn');
const accountsTable = document.getElementById('accounts-table');
const loadingState = document.getElementById('loading-state');
const emptyState = document.getElementById('empty-state');
const accountDetailsModal = document.getElementById('account-details-modal');
const accountDetailsContent = document.getElementById('account-details-content');

let currentAccountId = null;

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

function formatCurrency(amount) {
    return 'LKR ' + new Intl.NumberFormat('en-LK', {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
    }).format(amount);
}

function getStatusClass(status) {
    switch (status) {
        case 'PENDING':
            return 'bg-yellow-100 text-yellow-800';
        case 'ACTIVE':
            return 'bg-green-100 text-green-800';
        case 'INACTIVE':
            return 'bg-gray-100 text-gray-800';
        case 'SUSPENDED':
            return 'bg-red-100 text-red-800';
        case 'CLOSED':
            return 'bg-gray-100 text-gray-800';
        case 'BLOCKED':
            return 'bg-red-100 text-red-800';
        default:
            return 'bg-gray-100 text-gray-800';
    }
}

document.addEventListener('DOMContentLoaded', () => {
    initializeEventListeners();
    loadAccounts();
});

async function viewAccountDetails(accountId) {
    try {
        showLoading(true);
        
        const response = await fetch(`${window.contextPath}/api/admin/accounts/${accountId}`);
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        
        if (data.success) {
            currentAccountId = accountId;
            renderAccountDetails(data.data);
            showModal();
        } else {
            showErrorToast(data.message || 'Failed to load account details');
        }
    } catch (error) {
        console.error('Error loading account details:', error);
        showErrorToast('Failed to load account details. Please try again.');
    } finally {
        showLoading(false);
    }
}

function showModal() {
    accountDetailsModal.classList.remove('hidden');
    // Trigger reflow to ensure transition works
    accountDetailsModal.offsetHeight;
    accountDetailsModal.classList.add('modal-active');
}

function hideModal() {
    accountDetailsModal.classList.remove('modal-active');
    // Wait for animation to complete before hiding
    setTimeout(() => {
        accountDetailsModal.classList.add('hidden');
        // Reload the page after modal is closed
        window.location.reload();
    }, 300);
}

function initializeEventListeners() {
    searchInput.addEventListener('input', debounce(() => {
        loadAccounts();
    }, 300));

    statusFilter.addEventListener('change', () => {
        loadAccounts();
    });

    refreshBtn.addEventListener('click', () => {
        loadAccounts();
    });

    document.querySelectorAll('.modal-close').forEach(button => {
        button.addEventListener('click', () => {
            hideModal();
        });
    });

    accountDetailsModal.addEventListener('click', (e) => {
        if (e.target === accountDetailsModal) {
            hideModal();
        }
    });

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && !accountDetailsModal.classList.contains('hidden')) {
            hideModal();
        }
    });
}

async function loadAccounts() {
    try {
        showLoading(true);
        
        const searchTerm = searchInput.value.trim();
        const status = statusFilter.value;
        
        const response = await fetch(`${window.contextPath}/api/admin/accounts?search=${encodeURIComponent(searchTerm)}&status=${encodeURIComponent(status)}`);
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        
        if (data.success) {
            renderAccountsTable(data.data);
        } else {
            showErrorToast(data.message || 'Failed to load accounts');
        }
    } catch (error) {
        console.error('Error loading accounts:', error);
        showErrorToast('Failed to load accounts. Please try again.');
    } finally {
        showLoading(false);
    }
}

function renderAccountsTable(accounts) {
    if (!accounts || accounts.length === 0) {
        accountsTable.innerHTML = '';
        emptyState.classList.remove('hidden');
        return;
    }

    emptyState.classList.add('hidden');
    accountsTable.innerHTML = accounts.map(account => `
        <tr class="bg-white border-b hover:bg-gray-50">
            <td class="px-6 py-4 whitespace-nowrap">
                <div class="text-sm font-medium text-gray-900">${account.accountNumber}</div>
            </td>
            <td class="px-6 py-4 whitespace-nowrap">
                <div class="text-sm text-gray-900">${account.accountType}</div>
            </td>
            <td class="px-6 py-4 whitespace-nowrap">
                <div class="flex items-center">
                    <div class="flex-shrink-0 h-8 w-8">
                        <div class="h-8 w-8 rounded-full bg-gray-200 flex items-center justify-center">
                            <i class="fas fa-user text-gray-500"></i>
                        </div>
                    </div>
                    <div class="ml-4">
                        <div class="text-sm font-medium text-gray-900">${account.user.firstName} ${account.user.lastName}</div>
                        <div class="text-sm text-gray-500">${account.user.email}</div>
                    </div>
                </div>
            </td>
            <td class="px-6 py-4 whitespace-nowrap">
                <div class="text-sm text-gray-900">${formatCurrency(account.balance)}</div>
            </td>
            <td class="px-6 py-4 whitespace-nowrap">
                <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${getStatusClass(account.status)}">
                    ${account.status}
                </span>
            </td>
            <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                <button onclick="viewAccountDetails('${account.id}')" 
                        class="text-blue-600 hover:text-blue-900">
                    View Details
                </button>
            </td>
        </tr>
    `).join('');
}

async function changeAccountStatus(accountId) {
    const statusSelect = document.getElementById('status-change');
    const reasonTextarea = document.getElementById('status-change-reason');
    
    const newStatus = statusSelect.value;
    const reason = reasonTextarea.value.trim();
    
    if (!newStatus) {
        showErrorToast('Please select a new status');
        return;
    }
    
    try {
        const response = await fetch(`${window.contextPath}/api/admin/accounts`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                accountId: accountId,
                status: newStatus,
                reason: reason
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            showSuccessToast(data.message || 'Status updated successfully');
            accountDetailsModal.classList.add('hidden');
            // Reload the page after successful status update
            window.location.reload();
        } else {
            showErrorToast(data.message || 'Failed to update status');
        }
    } catch (error) {
        console.error('Error updating account status:', error);
        showErrorToast('Failed to update status. Please try again.');
    }
}

function renderAccountDetails(account) {
    accountDetailsContent.innerHTML = `
        <div class="space-y-6">
            <!-- Account Information -->
            <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4 flex items-center">
                    <i class="fas fa-credit-card mr-2 text-blue-500"></i>
                    Account Information
                </h4>
                <div class="bg-gray-50 p-6 rounded-lg space-y-4">
                    <div class="grid grid-cols-2 gap-4">
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Account Number</p>
                            <p class="text-sm font-medium">${account.accountNumber}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Account Type</p>
                            <p class="text-sm font-medium">${account.accountType}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Balance</p>
                            <p class="text-sm font-medium">${formatCurrency(account.balance)}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Initial Deposit</p>
                            <p class="text-sm font-medium">${formatCurrency(account.initialDeposit)}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Created At</p>
                            <p class="text-sm font-medium">${formatDate(account.createdAt)}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Last Updated</p>
                            <p class="text-sm font-medium">${formatDate(account.updatedAt)}</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Customer Information -->
            <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4 flex items-center">
                    <i class="fas fa-user mr-2 text-blue-500"></i>
                    Customer Information
                </h4>
                <div class="bg-gray-50 p-6 rounded-lg space-y-4">
                    <div class="grid grid-cols-2 gap-4">
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Name</p>
                            <p class="text-sm font-medium">${account.user.firstName} ${account.user.lastName}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Email</p>
                            <p class="text-sm font-medium">${account.user.email}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Phone</p>
                            <p class="text-sm font-medium">${account.user.phone}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">National ID</p>
                            <p class="text-sm font-medium">${account.user.nationalId}</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Branch Information -->
            <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4 flex items-center">
                    <i class="fas fa-building mr-2 text-blue-500"></i>
                    Branch Information
                </h4>
                <div class="bg-gray-50 p-6 rounded-lg space-y-4">
                    <div class="grid grid-cols-2 gap-4">
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Branch Name</p>
                            <p class="text-sm font-medium">${account.branch.name}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Location</p>
                            <p class="text-sm font-medium">${account.branch.location}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Branch Phone</p>
                            <p class="text-sm font-medium">${account.branch.phone}</p>
                        </div>
                        <div>
                            <p class="text-sm font-medium text-gray-500 mb-1">Branch Email</p>
                            <p class="text-sm font-medium">${account.branch.email}</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Status Section -->
            <div>
                <h4 class="text-lg font-semibold text-gray-800 mb-4 flex items-center">
                    <i class="fas fa-shield-alt mr-2 text-blue-500"></i>
                    Account Status
                </h4>
                <div class="bg-gray-50 p-6 rounded-lg space-y-6">
                    <div>
                        <p class="text-sm font-medium text-gray-500 mb-2">Current Status</p>
                        <span class="px-4 py-2 rounded-full text-sm font-medium ${getStatusClass(account.status)} inline-flex items-center">
                            <i class="fas fa-circle text-xs mr-2"></i>
                            ${account.status}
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
                                <option value="INACTIVE">Inactive</option>
                                <option value="SUSPENDED">Suspended</option>
                                <option value="CLOSED">Closed</option>
                                <option value="BLOCKED">Blocked</option>
                            </select>
                            <button onclick="changeAccountStatus('${account.id}')"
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

function showLoading(show) {
    loadingState.classList.toggle('hidden', !show);
    if (show) {
        accountsTable.innerHTML = '';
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