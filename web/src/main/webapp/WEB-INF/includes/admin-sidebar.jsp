<!-- Sidebar -->
<div id="sidebar" class="sidebar-transition w-64 bg-white shadow-lg border-r border-gray-200 fixed h-full z-20 lg:translate-x-0 -translate-x-full transition-transform duration-300 ease-in-out">
    <!-- Logo and Title -->
    <div class="p-6">
        <div class="flex items-center space-x-3">
            <div class="w-8 h-8 bg-sky-600 rounded flex items-center justify-center">
                <i class="fas fa-university text-white"></i>
            </div>
            <div>
                <h1 class="text-base font-semibold text-gray-800">UniBank</h1>
                <p class="text-xs text-gray-500">Admin Portal</p>
            </div>
        </div>
    </div>
    
    <!-- Navigation -->
    <nav class="mt-2">
        <div class="px-3 space-y-1">
            <a href="${pageContext.request.contextPath}/admin/admin-dashboard.jsp" 
               class="flex items-center space-x-3 px-4 py-3 text-gray-700 rounded-lg hover:bg-sky-600 hover:text-white transition-colors ${pageContext.request.servletPath.endsWith('/admin-dashboard.jsp') ? 'bg-sky-600 text-white' : ''}">
                <i class="fas fa-tachometer-alt w-5"></i>
                <span>Dashboard</span>
            </a>
            
            <a href="${pageContext.request.contextPath}/admin/customers.jsp" 
               class="flex items-center space-x-3 px-4 py-3 text-gray-700 rounded-lg hover:bg-sky-600 hover:text-white transition-colors ${pageContext.request.servletPath.endsWith('/customers.jsp') ? 'bg-sky-600 text-white' : ''}">
                <i class="fas fa-users w-5"></i>
                <span>Customers</span>
            </a>
            
            <a href="${pageContext.request.contextPath}/admin/accounts.jsp" 
               class="flex items-center space-x-3 px-4 py-3 text-gray-700 rounded-lg hover:bg-sky-600 hover:text-white transition-colors ${pageContext.request.servletPath.endsWith('/accounts.jsp') ? 'bg-sky-600 text-white' : ''}">
                <i class="fas fa-credit-card w-5"></i>
                <span>Accounts</span>
            </a>
            
            <a href="${pageContext.request.contextPath}/admin/transactions.jsp" 
               class="flex items-center space-x-3 px-4 py-3 text-gray-700 rounded-lg hover:bg-sky-600 hover:text-white transition-colors ${pageContext.request.servletPath.endsWith('/transactions.jsp') ? 'bg-sky-600 text-white' : ''}">
                <i class="fas fa-exchange-alt w-5"></i>
                <span>Transactions</span>
            </a>
        </div>
        
        <!-- Logout at bottom -->
        <div class="absolute bottom-0 left-0 right-0 p-3">
            <button id="adminLogoutBtn"
                    class="w-full flex items-center space-x-3 px-4 py-3 text-gray-700 rounded-lg hover:bg-red-100 hover:text-red-600 transition-colors">
                <i class="fas fa-sign-out-alt w-5"></i>
                <span>Logout</span>
            </button>
        </div>
    </nav>
</div> 