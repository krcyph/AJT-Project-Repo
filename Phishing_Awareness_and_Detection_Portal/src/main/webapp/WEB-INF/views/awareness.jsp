<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Phishing Awareness - PhishGuard</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Inter', 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #f8f9fc; }
        .navbar { background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%); color: white; padding: 18px 40px; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 4px 20px rgba(30, 64, 175, 0.15); }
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
        .container { max-width: 1050px; margin: 40px auto; padding: 0 30px; }
        .hero { background: white; padding: 45px; border-radius: 16px; margin-bottom: 30px; text-align: center; box-shadow: 0 2px 12px rgba(0,0,0,0.06); border: 1px solid #e5e7eb; }
        .hero h2 { font-size: 2.8em; color: #1e293b; margin-bottom: 15px; font-weight: 700; }
        .hero p { font-size: 1.2em; color: #64748b; }
        .section { background: white; padding: 35px; border-radius: 16px; margin-bottom: 25px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); border: 1px solid #e5e7eb; }
        .section h3 { color: #1e40af; margin-bottom: 18px; font-size: 1.6em; font-weight: 600; }
        .section p { color: #64748b; line-height: 1.8; margin-bottom: 15px; }
        .tip-box { background: #eff6ff; border-left: 4px solid #3b82f6; padding: 18px; margin: 15px 0; border-radius: 10px; }
        .warning-box { background: #fef3c7; border-left: 4px solid #f59e0b; padding: 18px; margin: 15px 0; border-radius: 10px; }
        .danger-box { background: #fef2f2; border-left: 4px solid #ef4444; padding: 18px; margin: 15px 0; border-radius: 10px; }
        ul { margin-left: 25px; color: #475569; line-height: 1.8; }
        .example { background: #f8f9fc; padding: 18px; border-radius: 10px; margin: 15px 0; font-family: 'Courier New', monospace; border: 1px solid #e5e7eb; color: #1e293b; }
        .quiz { background: #f0fdf4; padding: 30px; border-radius: 14px; margin-top: 30px; border: 2px solid #86efac; }
        .quiz h4 { color: #166534; margin-bottom: 18px; font-size: 1.3em; font-weight: 600; }
        .quiz-item { margin: 20px 0; }
        .quiz-item strong { display: block; margin-bottom: 10px; color: #1e293b; }
    </style>
</head>
<body>
    <nav class="navbar">
        <h1>🛡️ PhishGuard - User Dashboard</h1>
        <% if (session != null && session.getAttribute("userId") != null) {
            String username = (String) session.getAttribute("username");
        %>
            <div class="nav-items">
                <a href="<%= request.getContextPath() %>/user/dashboard" class="nav-btn">🏠 Dashboard</a>
                <a href="<%= request.getContextPath() %>/user/my-reports" class="nav-btn">📊 My Reports</a>
                <a href="<%= request.getContextPath() %>/awareness" class="nav-btn">📚 Learn About Phishing</a>
                <div class="dropdown">
                    <button class="dropdown-toggle">
                        <span class="profile-info">👤 <%= username %></span> ▾
                    </button>
                    <div class="dropdown-content">
                        <a href="<%= request.getContextPath() %>/logout">🚪 Logout</a>
                    </div>
                </div>
            </div>
        <% } else { %>
            <div class="nav-items">
                <a href="<%= request.getContextPath() %>/" class="nav-btn">🏠 Home</a>
                <a href="<%= request.getContextPath() %>/login" class="nav-btn">🔐 Login</a>
                <a href="<%= request.getContextPath() %>/register" class="nav-btn">📝 Register</a>
            </div>
        <% } %>
    </nav>

    <div class="container">
        <div class="hero">
            <h2>📚 Phishing Awareness & Prevention</h2>
            <p>Learn how to identify and protect yourself from phishing attacks</p>
        </div>

        <div class="section">
            <h3>🎣 What is Phishing?</h3>
            <p>Phishing is a cybercrime where attackers impersonate legitimate organizations to steal sensitive information like passwords, credit card numbers, or personal data. These attacks typically come through email, text messages, or fake websites.</p>

            <div class="danger-box">
                <strong>⚠️ Common Targets:</strong> Banking credentials, social media accounts, email passwords, credit card information, social security numbers
            </div>
        </div>

        <div class="section">
            <h3>🔍 How to Spot Phishing Attempts</h3>

            <div class="tip-box">
                <strong>1. Check the Sender's Email Address</strong>
                <p>Legitimate companies use professional email domains. Be suspicious of:</p>
                <ul>
                    <li>Misspelled domain names (e.g., "paypa1.com" instead of "paypal.com")</li>
                    <li>Generic email services (gmail.com, yahoo.com) for business communication</li>
                    <li>Random numbers or letters in the domain</li>
                </ul>
            </div>

            <div class="tip-box">
                <strong>2. Examine the URL Before Clicking</strong>
                <p>Hover over links to see the actual destination. Watch out for:</p>
                <ul>
                    <li>HTTP instead of HTTPS</li>
                    <li>Shortened URLs (bit.ly, tinyurl) hiding the real destination</li>
                    <li>URLs with "@" symbols (redirects)</li>
                    <li>Suspicious subdomains (secure-paypal.malicious.com)</li>
                </ul>
                <div class="example">
                    Real: https://www.paypal.com/signin<br>
                    Fake: http://paypal-secure.tk/signin<br>
                    Fake: https://paypal.verify-account.com
                </div>
            </div>

            <div class="tip-box">
                <strong>3. Look for Urgency and Threats</strong>
                <p>Phishing emails often create panic with messages like:</p>
                <ul>
                    <li>"Your account will be suspended in 24 hours!"</li>
                    <li>"Urgent: Verify your identity now!"</li>
                    <li>"Your payment failed - update immediately!"</li>
                    <li>"You've won a prize - claim within 1 hour!"</li>
                </ul>
            </div>

            <div class="tip-box">
                <strong>4. Check for Poor Grammar and Spelling</strong>
                <p>Professional companies proofread their communications. Be wary of:</p>
                <ul>
                    <li>Grammatical errors and typos</li>
                    <li>Awkward phrasing or sentence structure</li>
                    <li>Generic greetings ("Dear Customer" instead of your name)</li>
                </ul>
            </div>

            <div class="tip-box">
                <strong>5. Verify Requests for Personal Information</strong>
                <p>Legitimate companies NEVER ask for sensitive data via email:</p>
                <ul>
                    <li>Passwords or PINs</li>
                    <li>Social Security Numbers</li>
                    <li>Credit card CVV numbers</li>
                    <li>Account security questions</li>
                </ul>
            </div>
        </div>

        <div class="section">
            <h3>✅ Best Practices for Protection</h3>
            <ul>
                <li><strong>Type URLs directly:</strong> Don't click links in suspicious emails - type the website address manually</li>
                <li><strong>Use two-factor authentication:</strong> Add an extra layer of security to your accounts</li>
                <li><strong>Keep software updated:</strong> Update your browser, OS, and security software regularly</li>
                <li><strong>Use password managers:</strong> Generate and store strong, unique passwords</li>
                <li><strong>Verify before you trust:</strong> Contact companies directly using official phone numbers</li>
                <li><strong>Report suspicious emails:</strong> Forward phishing attempts to your IT department or the impersonated company</li>
                <li><strong>Use our tool:</strong> Submit suspicious URLs to PhishGuard for analysis!</li>
            </ul>
        </div>

        <div class="section">
            <h3>🚨 Real-World Examples</h3>

            <div class="warning-box">
                <strong>Example 1: Fake Banking Email</strong>
                <p><em>"Dear Customer, Your account has been locked due to suspicious activity. Click here to verify your identity within 24 hours to avoid permanent suspension."</em></p>
                <p><strong>Red Flags:</strong> Generic greeting, urgency, suspicious link, threats</p>
            </div>

            <div class="warning-box">
                <strong>Example 2: Fake Package Delivery</strong>
                <p><em>"Your package could not be delivered. Please update your address and payment information: http://fedex-track.tk"</em></p>
                <p><strong>Red Flags:</strong> Suspicious domain (.tk), asking for payment info, HTTP not HTTPS</p>
            </div>

            <div class="warning-box">
                <strong>Example 3: Fake Social Media Alert</strong>
                <p><em>"Someone tried to access your Facebook account. Secure it now: fb-security.com/verify"</em></p>
                <p><strong>Red Flags:</strong> Wrong domain (not facebook.com), urgency, suspicious URL</p>
            </div>
        </div>

        <div class="quiz">
            <h4>📝 Quick Knowledge Check</h4>

            <div class="quiz-item">
                <strong>Q1: Is this URL suspicious? "https://paypa1.com/signin"</strong>
                <p>✅ Yes! The "l" in PayPal is replaced with the number "1" - a common phishing technique.</p>
            </div>

            <div class="quiz-item">
                <strong>Q2: Should you click a link in an email claiming your account will be suspended?</strong>
                <p>✅ No! Contact the company directly using their official website or phone number to verify.</p>
            </div>

            <div class="quiz-item">
                <strong>Q3: Is HTTP as secure as HTTPS?</strong>
                <p>✅ No! HTTPS encrypts your data. Never enter sensitive information on HTTP sites.</p>
            </div>

            <div class="quiz-item">
                <strong>Q4: Can you trust an email just because it looks professional?</strong>
                <p>✅ No! Phishers can copy logos, layouts, and branding. Always verify the sender and links.</p>
            </div>
        </div>

        <div class="section" style="text-align: center; padding: 40px;">
            <h3>🛡️ Stay Protected with PhishGuard</h3>
            <p style="margin: 20px 0;">Use our detection tool to analyze suspicious URLs before clicking them!</p>
            <% if (session != null && session.getAttribute("userId") != null) { %>
                <a href="<%= request.getContextPath() %>/user/submit-report" style="display: inline-block; padding: 15px 30px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; text-decoration: none; border-radius: 8px; font-weight: 600;">Submit a Suspicious URL</a>
            <% } else { %>
                <a href="<%= request.getContextPath() %>/register" style="display: inline-block; padding: 15px 30px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; text-decoration: none; border-radius: 8px; font-weight: 600;">Register to Get Started</a>
            <% } %>
        </div>
    </div>
</body>
</html>

