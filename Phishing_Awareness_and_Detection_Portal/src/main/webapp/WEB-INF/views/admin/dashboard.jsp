<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String role = (String) session.getAttribute("role");
    if (!"ADMIN".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/user/dashboard");
        return;
    }
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - PhishGuard</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Inter', 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #f8f9fc; }
        .navbar { background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%); color: white; padding: 18px 40px; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 4px 20px rgba(15, 23, 42, 0.15); }
        .navbar h1 { font-size: 1.4em; font-weight: 600; letter-spacing: -0.5px; }
        .navbar .nav-items { display: flex; align-items: center; gap: 12px; }
        .nav-btn { color: white; text-decoration: none; padding: 10px 18px; background: rgba(255,255,255,0.15); border-radius: 8px; font-size: 0.9em; font-weight: 500; transition: all 0.3s ease; border: none; cursor: pointer; }
        .nav-btn:hover { background: rgba(255,255,255,0.25); transform: translateY(-2px); }
        .dropdown { position: relative; display: inline-block; }
        .dropdown-toggle { color: white; text-decoration: none; padding: 10px 18px; background: rgba(255,255,255,0.15); border-radius: 8px; cursor: pointer; display: flex; align-items: center; gap: 8px; border: none; font-size: 0.9em; font-weight: 500; transition: all 0.3s ease; }
        .dropdown-toggle:hover { background: rgba(255,255,255,0.25); transform: translateY(-2px); }
        .dropdown-content { display: none; position: absolute; background-color: white; min-width: 180px; box-shadow: 0 10px 40px rgba(0,0,0,0.15); border-radius: 10px; z-index: 1; right: 0; top: 100%; margin-top: 2px; overflow: hidden; border: 1px solid #e5e7eb; }
        .dropdown-content a { color: #1f2937; padding: 14px 18px; text-decoration: none; display: flex; align-items: center; gap: 8px; transition: all 0.2s ease; font-size: 0.9em; }
        .dropdown-content a:hover { background-color: #f3f4f6; color: #3b82f6; }
        .dropdown:hover .dropdown-content { display: block; }
        .profile-info { font-size: 0.9em; display: flex; align-items: center; gap: 6px; }
        .admin-badge { background: #fbbf24; color: #0f172a; padding: 3px 8px; border-radius: 6px; font-size: 0.75em; font-weight: 700; margin-left: 5px; }
        .container { max-width: 1200px; margin: 40px auto; padding: 0 30px; }
        .welcome-section { background: white; padding: 35px 40px; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); margin-bottom: 30px; border-left: 5px solid #0f172a; }
        .welcome-section h2 { color: #1e293b; margin-bottom: 10px; font-size: 1.8em; font-weight: 600; }
        .welcome-section p { color: #64748b; font-size: 0.95em; }
        .admin-actions { background: white; padding: 35px 40px; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); margin-bottom: 30px; }
        .admin-actions h3 { color: #1e293b; margin-bottom: 20px; font-size: 1.4em; font-weight: 600; }
        .actions-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 20px; }
        .action-card { background: linear-gradient(135deg, #f8f9fc 0%, #ffffff 100%); padding: 30px; border-radius: 12px; border: 2px solid #e5e7eb; transition: all 0.3s ease; cursor: pointer; text-decoration: none; display: block; }
        .action-card:hover { border-color: #0f172a; transform: translateY(-4px); box-shadow: 0 8px 24px rgba(15, 23, 42, 0.15); }
        .action-icon { font-size: 2.5em; margin-bottom: 15px; }
        .action-title { color: #1e293b; font-size: 1.2em; font-weight: 600; margin-bottom: 10px; }
        .action-desc { color: #64748b; font-size: 0.9em; line-height: 1.5; }
        @media (max-width: 768px) {
            .navbar { flex-direction: column; gap: 15px; padding: 15px 20px; }
            .container { padding: 0 15px; }
            .actions-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <nav class="navbar">
        <h1>🛡️ PhishGuard - Admin Dashboard</h1>
        <div class="nav-items">
            <a href="<%= request.getContextPath() %>/admin/dashboard" class="nav-btn">🏠 Dashboard</a>
            <a href="<%= request.getContextPath() %>/admin/view-reports" class="nav-btn">📊 View Reports</a>
            <a href="<%= request.getContextPath() %>/admin/manage-blacklist" class="nav-btn">🚫 Blacklist</a>
            <div class="dropdown">
                <button class="dropdown-toggle">
                    <span class="profile-info">👑 <%= username %> <span class="admin-badge">ADMIN</span></span> ▾
                </button>
                <div class="dropdown-content">
                    <a href="<%= request.getContextPath() %>/logout">🚪 Logout</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container">
        <div class="welcome-section">
            <h2>👑 Admin Control Center</h2>
            <p>Manage user reports, maintain the blacklist, and monitor system security</p>
        </div>

        <div class="admin-actions">
            <h3>🎯 Admin Actions</h3>
            <div class="actions-grid">
                <a href="<%= request.getContextPath() %>/admin/view-reports" class="action-card">
                    <div class="action-icon">📊</div>
                    <div class="action-title">View All Reports</div>
                    <div class="action-desc">Review all phishing reports submitted by users and confirm phishing URLs</div>
                </a>
                <a href="<%= request.getContextPath() %>/admin/manage-blacklist" class="action-card">
                    <div class="action-icon">🚫</div>
                    <div class="action-title">Manage Blacklist</div>
                    <div class="action-desc">Add, remove, and manage domains in the phishing blacklist database</div>
                </a>
                <a href="<%= request.getContextPath() %>/user/dashboard" class="action-card">
                    <div class="action-icon">👤</div>
                    <div class="action-title">User View</div>
                    <div class="action-desc">Switch to regular user dashboard to test user experience</div>
                </a>
            </div>
        </div>
    </div>
</body>
</html>

