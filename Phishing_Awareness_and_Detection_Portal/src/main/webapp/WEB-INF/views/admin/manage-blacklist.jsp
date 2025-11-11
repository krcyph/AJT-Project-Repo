<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.phishguard.model.DomainBlacklist" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%
    if (session == null || session.getAttribute("userId") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String username = (String) session.getAttribute("username");
    List<DomainBlacklist> blacklist = (List<DomainBlacklist>) request.getAttribute("blacklist");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Blacklist - PhishGuard</title>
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
        .header { background: white; padding: 35px 40px; border-radius: 16px; margin-bottom: 25px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); border-left: 5px solid #ef4444; }
        .header h2 { color: #1e293b; font-weight: 600; margin-bottom: 8px; font-size: 1.8em; }
        .header p { color: #64748b; font-size: 0.95em; }
        .add-domain-section { background: white; padding: 30px; border-radius: 16px; margin-bottom: 25px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); }
        .add-domain-section h3 { color: #1e293b; font-weight: 600; margin-bottom: 20px; font-size: 1.3em; }
        .form-row { display: grid; grid-template-columns: 2fr 3fr 1fr; gap: 15px; align-items: end; }
        .form-group { display: flex; flex-direction: column; }
        .form-group label { color: #1e293b; font-weight: 600; margin-bottom: 8px; font-size: 0.9em; }
        .form-group input, .form-group textarea { padding: 12px 14px; border: 2px solid #e5e7eb; border-radius: 8px; font-size: 0.95em; font-family: inherit; transition: all 0.3s ease; }
        .form-group input:focus, .form-group textarea:focus { outline: none; border-color: #3b82f6; box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.1); }
        .btn { padding: 12px 24px; border: none; border-radius: 8px; cursor: pointer; font-size: 0.9em; font-weight: 600; transition: all 0.3s ease; }
        .btn-primary { background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%); color: white; }
        .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(59, 130, 246, 0.3); }
        .btn-danger { background: linear-gradient(135deg, #dc2626, #ef4444); color: white; padding: 8px 16px; font-size: 0.85em; }
        .btn-danger:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(220, 38, 38, 0.3); }
        .blacklist-table { background: white; padding: 30px; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); }
        .blacklist-table h3 { color: #1e293b; font-weight: 600; margin-bottom: 20px; font-size: 1.3em; }
        .blacklist-grid { display: grid; gap: 15px; }
        .blacklist-item { background: #f8f9fc; padding: 20px; border-radius: 12px; border: 1px solid #e5e7eb; transition: all 0.3s ease; }
        .blacklist-item:hover { transform: translateY(-2px); box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08); border-color: #ef4444; }
        .domain-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
        .domain { font-size: 1.1em; font-weight: 600; color: #ef4444; font-family: 'Consolas', 'Courier New', monospace; }
        .reason { color: #64748b; margin-bottom: 10px; font-size: 0.9em; line-height: 1.5; }
        .meta { color: #94a3b8; font-size: 0.85em; }
        .empty-state { background: white; padding: 60px; text-align: center; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); }
        .empty-state p { color: #94a3b8; font-size: 1.1em; }
        .success-message { background: #dcfce7; border-left: 4px solid #10b981; color: #166534; padding: 14px 18px; border-radius: 8px; margin-bottom: 20px; }
        .error-message { background: #fef2f2; border-left: 4px solid #ef4444; color: #991b1b; padding: 14px 18px; border-radius: 8px; margin-bottom: 20px; }
        @media (max-width: 768px) {
            .navbar { flex-direction: column; gap: 15px; padding: 15px 20px; }
            .container { padding: 0 15px; }
            .form-row { grid-template-columns: 1fr; }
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
        <div class="header">
            <h2>🚫 Domain Blacklist Management</h2>
            <p>Manage domains confirmed as phishing sites</p>
        </div>

        <% if (request.getAttribute("success") != null) { %>
            <div class="success-message">
                <%= request.getAttribute("success") %>
            </div>
        <% } %>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error-message">
                <%= request.getAttribute("error") %>
            </div>
        <% } %>

        <div class="add-domain-section">
            <h3>➕ Add New Domain to Blacklist</h3>
            <form action="<%= request.getContextPath() %>/admin/add-blacklist" method="post">
                <div class="form-row">
                    <div class="form-group">
                        <label for="domain">Domain *</label>
                        <input type="text" id="domain" name="domain" required
                               placeholder="example.com"
                               pattern="^[a-zA-Z0-9][a-zA-Z0-9-_.]+\.[a-zA-Z]{2,}$"
                               title="Enter a valid domain name">
                    </div>
                    <div class="form-group">
                        <label for="reason">Reason *</label>
                        <input type="text" id="reason" name="reason" required
                               placeholder="Why is this domain blacklisted?">
                    </div>
                    <div class="form-group">
                        <button type="submit" class="btn btn-primary">Add to Blacklist</button>
                    </div>
                </div>
            </form>
        </div>

        <div class="blacklist-table">
            <h3>📋 Blacklisted Domains (<%= blacklist != null ? blacklist.size() : 0 %>)</h3>

            <% if (blacklist == null || blacklist.isEmpty()) { %>
                <div class="empty-state">
                    <p>🔓 No domains in blacklist yet</p>
                </div>
            <% } else { %>
                <div class="blacklist-grid">
                    <%
                        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMM dd, yyyy 'at' hh:mm a");
                        for (DomainBlacklist item : blacklist) {
                            if (item.getIsActive()) {
                    %>
                        <div class="blacklist-item">
                            <div class="domain-header">
                                <div class="domain">🚫 <%= item.getDomain() %></div>
                                <form action="<%= request.getContextPath() %>/admin/remove-blacklist" method="post" style="display: inline;">
                                    <input type="hidden" name="id" value="<%= item.getId() %>">
                                    <button type="submit" class="btn btn-danger"
                                            onclick="return confirm('Are you sure you want to remove this domain from the blacklist?')">
                                        Remove
                                    </button>
                                </form>
                            </div>
                            <div class="reason"><strong>Reason:</strong> <%= item.getReason() != null ? item.getReason() : "No reason provided" %></div>
                            <div class="meta">
                                <strong>Added by:</strong> <%= item.getAddedBy() != null ? item.getAddedBy().getUsername() : "System" %> •
                                <strong>Date:</strong> <%= item.getAddedAt().format(formatter) %>
                            </div>
                        </div>
                    <%
                            }
                        }
                    %>
                </div>
            <% } %>
        </div>
    </div>
</body>
</html>

