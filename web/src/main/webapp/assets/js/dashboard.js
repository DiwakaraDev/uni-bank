document.addEventListener('DOMContentLoaded', function() {
    document.body.classList.remove('loaded');
    
    fetchDashboardData();

    const refreshBtn = document.querySelector('.refresh-btn');
    if (refreshBtn) {
        refreshBtn.addEventListener('click', fetchDashboardData);
    }
});

function fetchDashboardData() {
    fetch(window.location.pathname.substring(0, window.location.pathname.indexOf('/', 1)) + '/api/dashboard')
        .then(response => {
            if (!response.ok) {
                throw new Error('Network response was not ok');
            }
            return response.json();
        })
        .then(data => {
            updateDashboard(data);
            document.body.classList.add('loaded');
        })
        .catch(error => {
            console.error('Error fetching dashboard data:', error);
            showErrorToast('Failed to load dashboard data. Please try again.');
            document.body.classList.add('loaded');
        });
}

function updateDashboard(data) {
    document.querySelector('.text-4xl.font-bold').textContent = formatCurrency(data.totalBalance);
    
    const statsElements = document.querySelectorAll('.bg-white\\/10 .text-2xl.font-semibold');
    statsElements[0].textContent = formatCurrency(data.monthlyIncome);
    statsElements[1].textContent = formatCurrency(data.monthlyExpenses);

    const accountDetailsContainer = document.querySelector('.bg-white.rounded-lg.shadow-lg.p-6 .space-y-3');
    if (accountDetailsContainer) {
        const details = accountDetailsContainer.querySelectorAll('.flex.justify-between');
        details.forEach(detail => {
            const label = detail.querySelector('.text-sm.text-gray-500').textContent.trim();
            const valueElement = detail.querySelector('.text-sm.font-medium');
            
            switch(label) {
                case 'Account Number':
                    valueElement.textContent = maskAccountNumber(data.accountNumber);
                    break;
                case 'Account Type':
                    valueElement.textContent = data.accountType;
                    break;
                case 'Branch':
                    valueElement.textContent = data.branchName;
                    break;
                case 'SWIFT Code':
                    valueElement.textContent = data.swiftCode;
                    break;
            }
        });
    }

    const transactionsContainer = document.querySelector('.space-y-4');
    transactionsContainer.innerHTML = ''; // Clear existing transactions

    data.recentTransactions.forEach(transaction => {
        const transactionHtml = createTransactionElement(transaction);
        transactionsContainer.innerHTML += transactionHtml;
    });
}

function createTransactionElement(transaction) {
    const isCredit = transaction.type === 'CREDIT';
    const iconColor = isCredit ? 'green' : 'red';
    const amountColor = isCredit ? 'text-green-600' : 'text-red-600';
    const amountPrefix = isCredit ? '+ ' : '- ';
    const formattedDate = new Date(transaction.timestamp).toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
    });

    return `
        <div class="flex items-center justify-between p-4 hover:bg-gray-50 rounded-lg transition-colors">
            <div class="flex items-center space-x-4">
                <div class="bg-${iconColor}-100 p-3 rounded-full">
                    <svg class="w-6 h-6 text-${iconColor}-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" 
                              d="${isCredit ? 'M7 11l5-5m0 0l5 5m-5-5v12' : 'M17 13l-5 5m0 0l-5-5m5 5V6'}">
                        </path>
                    </svg>
                </div>
                <div>
                    <p class="text-sm font-medium text-gray-900">${transaction.description}</p>
                    <p class="text-xs text-gray-500">${formattedDate}</p>
                </div>
            </div>
            <p class="text-sm font-semibold ${amountColor}">${amountPrefix}${formatCurrency(transaction.amount)}</p>
        </div>
    `;
}

function formatCurrency(amount) {
    return 'LKR ' + new Intl.NumberFormat('en-LK', {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
    }).format(amount);
}

function maskAccountNumber(accountNumber) {
    if (!accountNumber) return '****-****-****';
    const visible = accountNumber.slice(-4);
    return `****-****-${visible}`;
}
