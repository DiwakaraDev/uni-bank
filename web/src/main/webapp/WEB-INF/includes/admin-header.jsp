<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!-- Set context path for JavaScript -->
<script>
    window.contextPath = '${pageContext.request.contextPath}';
</script>

<!-- Tailwind CSS -->
<script src="https://cdn.tailwindcss.com"></script>
<script>
    tailwind.config = {
        theme: {
            extend: {
                colors: {
                    primary: '#0ea5e9'
                }
            }
        }
    }
</script>

<!-- Font Awesome -->
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

<!-- Toastify -->
<link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/toastify-js/src/toastify.min.css">
<script type="text/javascript" src="https://cdn.jsdelivr.net/npm/toastify-js"></script>

<!-- Custom Scripts -->
<script>
    // Function to load script only once
    function loadScriptOnce(src) {
        if (!document.querySelector(`script[src="${src}"]`)) {
            const script = document.createElement('script');
            script.src = src;
            document.head.appendChild(script);
        }
    }
    
    // Load custom scripts
    loadScriptOnce('${pageContext.request.contextPath}/assets/js/toast-utils.js');
    loadScriptOnce('${pageContext.request.contextPath}/assets/js/adminLogout.js');
</script>

<!-- Common Admin Styles -->
<style>
    .sidebar-transition { transition: all 0.3s ease; }
    body { overflow: hidden; }
    #sidebar { overflow-y: auto; height: 100vh; }
    .main-content { overflow-y: auto; height: 100vh; display: flex; flex-direction: column; }
    .main-content header { flex-shrink: 0; }
    .main-content main { flex-grow: 1; overflow-y: auto; padding: 1.5rem; }
</style> 