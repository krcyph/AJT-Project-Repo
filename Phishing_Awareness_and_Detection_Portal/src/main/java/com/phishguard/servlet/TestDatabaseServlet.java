package com.phishguard.servlet;

import com.phishguard.model.User;
import com.phishguard.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/test-db")
public class TestDatabaseServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<!DOCTYPE html>");
        out.println("<html>");
        out.println("<head>");
        out.println("<title>Database Connection Test</title>");
        out.println("<style>");
        out.println("body { font-family: Arial, sans-serif; margin: 40px; background-color: #f4f4f9; }");
        out.println("h1 { color: #333; }");
        out.println(".success { color: green; font-weight: bold; }");
        out.println(".error { color: red; font-weight: bold; }");
        out.println(".info { background-color: #e7f3fe; border-left: 4px solid #2196F3; padding: 10px; margin: 10px 0; }");
        out.println("table { border-collapse: collapse; width: 100%; margin-top: 20px; }");
        out.println("th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }");
        out.println("th { background-color: #4CAF50; color: white; }");
        out.println("</style>");
        out.println("</head>");
        out.println("<body>");
        out.println("<h1>Phishing Detection Portal - Database Connection Test</h1>");

        Session session = null;
        Transaction transaction = null;

        try {
            // Get Hibernate session
            session = HibernateUtil.getSessionFactory().openSession();
            transaction = session.beginTransaction();

            out.println("<div class='info'>");
            out.println("<p class='success'>✓ Database connection successful!</p>");
            out.println("<p>Hibernate SessionFactory initialized properly.</p>");
            out.println("</div>");

            // Test query - fetch all users
            List<User> users = session.createQuery("FROM User", User.class).list();

            out.println("<h2>Users in Database (" + users.size() + " found)</h2>");

            if (users.isEmpty()) {
                out.println("<p class='info'>No users found in database. Please run the schema.sql file first.</p>");
            } else {
                out.println("<table>");
                out.println("<tr>");
                out.println("<th>User ID</th>");
                out.println("<th>Username</th>");
                out.println("<th>Email</th>");
                out.println("<th>Role</th>");
                out.println("<th>Active</th>");
                out.println("<th>Created At</th>");
                out.println("</tr>");

                for (User user : users) {
                    out.println("<tr>");
                    out.println("<td>" + user.getUserId() + "</td>");
                    out.println("<td>" + user.getUsername() + "</td>");
                    out.println("<td>" + user.getEmail() + "</td>");
                    out.println("<td>" + user.getRole() + "</td>");
                    out.println("<td>" + user.getIsActive() + "</td>");
                    out.println("<td>" + user.getCreatedAt() + "</td>");
                    out.println("</tr>");
                }

                out.println("</table>");
            }

            transaction.commit();

            out.println("<div class='info'>");
            out.println("<h3>Database Configuration:</h3>");
            out.println("<p><strong>Database:</strong> phishing_detection_db</p>");
            out.println("<p><strong>Host:</strong> localhost:3306</p>");
            out.println("<p><strong>Connection:</strong> MySQL 8.0</p>");
            out.println("</div>");

            out.println("<p><a href='" + request.getContextPath() + "/'>← Back to Home</a></p>");

        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }

            out.println("<div class='error'>");
            out.println("<h2>✗ Database Connection Failed!</h2>");
            out.println("<p><strong>Error:</strong> " + e.getMessage() + "</p>");
            out.println("<h3>Troubleshooting Steps:</h3>");
            out.println("<ol>");
            out.println("<li>Make sure XAMPP MySQL is running</li>");
            out.println("<li>Check if database 'phishing_detection_db' exists</li>");
            out.println("<li>Run the schema.sql file in phpMyAdmin or MySQL Workbench</li>");
            out.println("<li>Verify MySQL credentials in hibernate.cfg.xml</li>");
            out.println("<li>Check if MySQL is running on port 3306</li>");
            out.println("</ol>");
            out.println("<h3>Stack Trace:</h3>");
            out.println("<pre>");
            e.printStackTrace(out);
            out.println("</pre>");
            out.println("</div>");

        } finally {
            if (session != null) {
                session.close();
            }
        }

        out.println("</body>");
        out.println("</html>");
    }
}

