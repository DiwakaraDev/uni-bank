// Wait for DOM to be fully loaded
document.addEventListener('DOMContentLoaded', function() {
    initializeSidebar();
    initializeClock();
    initializeDataRefresh();
    setActiveMenuItem();
    refreshDashboardData();
    const calculateInterestBtn = document.getElementById('calculateInterestBtn');
    if (calculateInterestBtn) {
        calculateInterestBtn.addEventListener('click', calculateMonthlyInterest);
    }
});

function setActiveMenuItem() {
    const currentPath = window.location.pathname;
    const menuItems = document.querySelectorAll('.sidebar-transition a');
    
    menuItems.forEach(item => {
        item.classList.remove('bg-sky-600', 'text-white');
        
        const href = item.getAttribute('href');
        if (href && currentPath.endsWith(href.split('/').pop())) {
            item.classList.add('bg-sky-600', 'text-white');
        }
    });
}

function initializeSidebar() {
    const sidebar = document.getElementById('sidebar');
    const sidebarToggle = document.getElementById('sidebar-toggle');
    const mainContent = document.getElementById('main-content');

    sidebarToggle.addEventListener('click', function() {
        sidebar.classList.toggle('-translate-x-full');
        mainContent.classList.toggle('lg:ml-64');
        mainContent.classList.toggle('ml-0');
    });

    document.addEventListener('click', function(event) {
        // Check if we're on mobile view
        if (window.innerWidth < 1024) {
            // If click is outside sidebar and not on toggle button
            if (!sidebar.contains(event.target) && !sidebarToggle.contains(event.target)) {
                sidebar.classList.add('-translate-x-full');
            }
        }
    });

    window.addEventListener('resize', function() {
        if (window.innerWidth >= 1024) {
            sidebar.classList.remove('-translate-x-full');
            mainContent.classList.add('lg:ml-64');
        } else {
            sidebar.classList.add('-translate-x-full');
            mainContent.classList.remove('lg:ml-64');
        }
    });
}

function initializeClock() {
    function updateClock() {
        const now = new Date();
        const timeString = now.toLocaleTimeString();
        const dateString = now.toLocaleDateString();
    }
    setInterval(updateClock, 1000);
}

function initializeDataRefresh() {
    setInterval(function() {
        refreshDashboardData();
    }, 30000);
}

function refreshDashboardData() {
    fetch('dashboard-data')
        .then(response => {
            if (!response.ok) {
                throw new Error('Network response was not ok');
            }
            return response.json();
        })
        .then(data => updateDashboardUI(data))
        .catch(error => {
            console.error('Error fetching dashboard data:', error);
        });
}

function updateDashboardUI(data) {
    document.getElementById('total-users').textContent = data.totalUsers;
    document.getElementById('pending-users').textContent = data.pendingUsers;
    document.getElementById('total-accounts').textContent = data.totalAccounts;
    document.getElementById('total-balance').textContent = 'LKR ' + new Intl.NumberFormat('en-LK', {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
    }).format(data.totalBalance);
    document.getElementById('total-transactions').textContent = data.totalTransactions;

    const pendingUsersCount = data.pendingUsers || 0;
    const pendingApprovalsBadge = document.getElementById('pending-approvals-count');
    if (pendingApprovalsBadge) {
        pendingApprovalsBadge.textContent = pendingUsersCount;
        pendingApprovalsBadge.style.display = pendingUsersCount === 0 ? 'none' : 'inline-flex';
    }

    const pendingAccountsCount = data.pendingAccounts || 0;
    const pendingAccountsBadge = document.getElementById('pending-accounts-count');
    if (pendingAccountsBadge) {
        pendingAccountsBadge.textContent = pendingAccountsCount;
        pendingAccountsBadge.style.display = pendingAccountsCount === 0 ? 'none' : 'inline-flex';
    }
}

function calculateMonthlyInterest() {
    fetch(window.contextPath + '/admin/api/interest/calculate', {
        method: 'GET',
        headers: {
            'Content-Type': 'application/json'
        }
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            showSuccessToast(data.message);
            // Refresh dashboard data to show updated balances
            refreshDashboardData();
        } else {
            showErrorToast(data.message);
        }
    })
    .catch(error => {
        console.error('Error:', error);
        showErrorToast('Failed to calculate interest');
    });
}
