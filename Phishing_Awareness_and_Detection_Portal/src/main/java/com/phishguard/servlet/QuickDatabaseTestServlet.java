package com.phishguard.servlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;

@WebServlet("/quick-test")
public class QuickDatabaseTestServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<!DOCTYPE html>");
        out.println("<html><head><title>Quick DB Test</title></head><body>");
        out.println("<h1>Quick Database Connection Test</h1>");

        // Test JDBC connection directly
        String url = "jdbc:mysql://localhost:3306/phishing_detection_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        String username = "root";
        String password = "";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, username, password);

            out.println("<h2 style='color:green;'>✓ JDBC Connection Successful!</h2>");
            out.println("<p>Database: " + conn.getCatalog() + "</p>");
            out.println("<p>MySQL version: " + conn.getMetaData().getDatabaseProductVersion() + "</p>");

            conn.close();

        } catch (Exception e) {
            out.println("<h2 style='color:red;'>✗ Connection Failed!</h2>");
            out.println("<p>Error: " + e.getMessage() + "</p>");
            out.println("<pre>");
            e.printStackTrace(out);
            out.println("</pre>");
        }

        out.println("<p><a href='" + request.getContextPath() + "/'>Back to Home</a></p>");
        out.println("</body></html>");
    }
}

