document.addEventListener('DOMContentLoaded', function() {
    const form = document.getElementById('sendMoneyForm');
    const fromAccountSelect = document.getElementById('fromAccount');
    const toAccountInput = document.getElementById('toAccount');
    const amountInput = document.getElementById('amount');
    const transferTypeInputs = document.getElementsByName('transferType');
    const datetimeContainer = document.getElementById('datetimeContainer');
    const scheduledTimeInput = document.getElementById('scheduledTime');
    const descriptionInput = document.getElementById('description');
    const submitBtn = document.getElementById('submitBtn');
    const loadingSpinner = document.getElementById('loadingSpinner');
    const balanceDisplay = document.getElementById('balanceDisplay');
    const balanceAmount = document.getElementById('balanceAmount');
    
    const now = new Date();
    scheduledTimeInput.min = now.toISOString().slice(0, 16);
    
    loadUserAccounts();
    
    transferTypeInputs.forEach(input => {
        input.addEventListener('change', function() {
            if (this.value === 'scheduled') {
                datetimeContainer.classList.add('show');
                scheduledTimeInput.required = true;
            } else {
                datetimeContainer.classList.remove('show');
                scheduledTimeInput.required = false;
            }
        });
    });
    
    async function loadUserAccounts() {
        try {
            const response = await fetch('api/accounts/user');
            if (!response.ok) throw new Error('Failed to load accounts');
            
            const accounts = await response.json();
            fromAccountSelect.innerHTML = accounts.map(account => 
                `<option value="${account.accountNumber}">Account ${account.accountNumber} (${account.accountType})</option>`
            ).join('');
            
            if (accounts.length > 0) {
                updateBalanceDisplay(accounts[0].balance);
            }
            
            fromAccountSelect.addEventListener('change', async function() {
                const selectedAccount = accounts.find(acc => acc.accountNumber === this.value);
                if (selectedAccount) {
                    updateBalanceDisplay(selectedAccount.balance);
                }
            });
            
        } catch (error) {
            showErrorToast('Failed to load accounts: ' + error.message);
        }
    }
    
    function updateBalanceDisplay(balance) {
        balanceAmount.textContent = 'LKR ' + parseFloat(balance).toLocaleString('en-LK', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        });
        balanceDisplay.classList.add('show');
    }
    
    form.addEventListener('submit', async function(e) {
        e.preventDefault();
        
        try {
            if (!validateForm()) {
                return;
            }
            
            setLoadingState(true);
            
            const transferData = {
                fromAccountId: fromAccountSelect.value,  // Send as string
                toAccountId: toAccountInput.value,       // Send as string
                amount: parseFloat(amountInput.value),
                description: descriptionInput.value,
                transferType: document.querySelector('input[name="transferType"]:checked').value
            };
            
            if (transferData.transferType === 'scheduled') {
                transferData.scheduledTime = scheduledTimeInput.value;
            }
            
            const response = await fetch('api/transactions/transfer', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(transferData)
            });
            
            const result = await response.json();
            
            if (result.success) {
                showSuccessToast(result.message);
                
                if (result.pdfReceipt) {
                    const pdfBlob = base64ToBlob(result.pdfReceipt, 'application/pdf');
                    
                    const downloadUrl = window.URL.createObjectURL(pdfBlob);
                    const link = document.createElement('a');
                    link.href = downloadUrl;
                    link.download = `transfer-receipt-${new Date().getTime()}.pdf`;
                    
                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);
                    
                    window.URL.revokeObjectURL(downloadUrl);
                }
                
                setTimeout(() => window.location.href = 'dashboard.jsp', 2000);
            } else {
                showErrorToast(result.message);
            }
            
        } catch (error) {
            showErrorToast('Transfer failed: ' + error.message);
        } finally {
            setLoadingState(false);
        }
    });
    
    function validateForm() {
        if (!form.checkValidity()) {
            form.reportValidity();
            return false;
        }
        
        const amount = parseFloat(amountInput.value);
        const balance = parseFloat(balanceAmount.textContent.replace(/[^0-9.-]+/g, ''));
        
        if (amount <= 0) {
            showErrorToast('Amount must be greater than 0');
            return false;
        }
        
        if (amount > balance) {
            showErrorToast('Insufficient balance');
            return false;
        }
        
        if (document.querySelector('input[name="transferType"]:checked').value === 'scheduled') {
            const scheduledTime = new Date(scheduledTimeInput.value);
            const now = new Date();
            
            if (scheduledTime < now) {
                showErrorToast('Scheduled time must be in the future');
                return false;
            }
        }
        
        return true;
    }
    
    function setLoadingState(loading) {
        submitBtn.disabled = loading;
        loadingSpinner.style.display = loading ? 'block' : 'none';
        document.getElementById('submitText').textContent = loading ? 'Processing...' : 'Send Money';
    }
}); 

function base64ToBlob(base64, type = 'application/pdf') {
    const byteCharacters = atob(base64);
    const byteArrays = [];
    
    for (let offset = 0; offset < byteCharacters.length; offset += 512) {
        const slice = byteCharacters.slice(offset, offset + 512);
        const byteNumbers = new Array(slice.length);
        
        for (let i = 0; i < slice.length; i++) {
            byteNumbers[i] = slice.charCodeAt(i);
        }
        
        const byteArray = new Uint8Array(byteNumbers);
        byteArrays.push(byteArray);
    }
    
    return new Blob(byteArrays, { type: type });
} 