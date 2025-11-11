<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Phishing Detection Portal</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            padding: 50px 45px;
            max-width: 650px;
            width: 100%;
            text-align: center;
        }

        h1 {
            color: #1e293b;
            margin-bottom: 12px;
            font-size: 2.8em;
            font-weight: 700;
        }

        .subtitle {
            color: #64748b;
            margin-bottom: 35px;
            font-size: 1.15em;
            line-height: 1.6;
        }

        .feature-list {
            text-align: left;
            margin: 35px 0;
            padding: 28px;
            background: #f8f9fc;
            border-radius: 14px;
            border: 2px solid #e5e7eb;
        }

        .feature-list h3 {
            color: #1e40af;
            margin-bottom: 18px;
            font-size: 1.3em;
            font-weight: 600;
        }

        .feature-list ul {
            list-style: none;
        }

        .feature-list li {
            padding: 10px 0;
            color: #475569;
            font-size: 0.95em;
        }

        .feature-list li:before {
            content: "✓ ";
            color: #22c55e;
            font-weight: bold;
            font-size: 1.2em;
            margin-right: 12px;
        }

        .btn {
            display: inline-block;
            padding: 14px 32px;
            margin: 12px 8px;
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            color: white;
            text-decoration: none;
            border-radius: 12px;
            font-weight: 600;
            font-size: 1.05em;
            transition: all 0.3s ease;
        }

        .btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(59, 130, 246, 0.4);
        }

        .btn-secondary {
            background: linear-gradient(135deg, #475569 0%, #64748b 100%);
        }

        .btn-secondary:hover {
            box-shadow: 0 10px 30px rgba(71, 85, 105, 0.4);
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🛡️ PhishGuard</h1>
        <p class="subtitle">Phishing Detection & Awareness Portal</p>

        <div class="feature-list">
            <h3>What We Offer</h3>
            <ul>
                <li>Real-time URL phishing detection</li>
                <li>Suspicious link analysis</li>
                <li>User-friendly reporting system</li>
                <li>Admin dashboard for monitoring</li>
                <li>Security awareness resources</li>
            </ul>
        </div>

        <div>
            <a href="<%= request.getContextPath() %>/login" class="btn">Login</a>
            <a href="<%= request.getContextPath() %>/register" class="btn">Register</a>
        </div>


        <p style="margin-top: 30px; color: #999; font-size: 0.9em;">
            © 2025 PhishGuard - Protecting users from phishing attacks
        </p>
    </div>
</body>
</html>
