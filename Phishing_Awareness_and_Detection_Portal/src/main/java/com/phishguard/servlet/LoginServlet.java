package com.phishguard.servlet;

import com.phishguard.model.User;
import com.phishguard.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.query.Query;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Forward to login page
        request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // Validation
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            request.setAttribute("error", "Username and password are required");
            request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
            return;
        }

        Session session = null;
        try {
            session = HibernateUtil.getSessionFactory().openSession();

            // Find user by username
            Query<User> query = session.createQuery(
                "FROM User WHERE username = :username AND isActive = true", User.class);
            query.setParameter("username", username);
            User user = query.uniqueResult();

            if (user != null && passwordEncoder.matches(password, user.getPasswordHash())) {
                // Login successful
                HttpSession httpSession = request.getSession();
                httpSession.setAttribute("userId", user.getUserId());
                httpSession.setAttribute("username", user.getUsername());
                httpSession.setAttribute("role", user.getRole());
                httpSession.setAttribute("email", user.getEmail());

                // Log successful login attempt
                logLoginAttempt(session, username, request.getRemoteAddr(), true, request.getHeader("User-Agent"));

                // Redirect based on role
                if ("ADMIN".equals(user.getRole())) {
                    response.sendRedirect(request.getContextPath() + "/admin/dashboard");
                } else {
                    response.sendRedirect(request.getContextPath() + "/user/dashboard");
                }
            } else {
                // Login failed
                if (session.getTransaction() == null || !session.getTransaction().isActive()) {
                    session.beginTransaction();
                }
                logLoginAttempt(session, username, request.getRemoteAddr(), false, request.getHeader("User-Agent"));
                session.getTransaction().commit();

                request.setAttribute("error", "Invalid username or password");
                request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "An error occurred during login. Please try again.");
            request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
        } finally {
            if (session != null) {
                session.close();
            }
        }
    }

    private void logLoginAttempt(Session session, String username, String ipAddress,
                                  boolean success, String userAgent) {
        try {
            if (session.getTransaction() == null || !session.getTransaction().isActive()) {
                session.beginTransaction();
            }

            session.createNativeQuery(
                "INSERT INTO login_attempts (username, ip_address, success, user_agent) " +
                "VALUES (:username, :ip, :success, :agent)")
                .setParameter("username", username)
                .setParameter("ip", ipAddress)
                .setParameter("success", success)
                .setParameter("agent", userAgent)
                .executeUpdate();

            session.getTransaction().commit();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}

