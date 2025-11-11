package com.phishguard.servlet;

import com.phishguard.model.DomainBlacklist;
import com.phishguard.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.query.Query;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/manage-blacklist")
public class ManageBlacklistServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String role = (String) session.getAttribute("role");
        if (!"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        Session dbSession = null;
        try {
            dbSession = HibernateUtil.getSessionFactory().openSession();

            Query<DomainBlacklist> query = dbSession.createQuery(
                "FROM DomainBlacklist WHERE isActive = true ORDER BY addedAt DESC",
                DomainBlacklist.class);

            List<DomainBlacklist> blacklist = query.list();

            request.setAttribute("blacklist", blacklist);
            request.getRequestDispatcher("/WEB-INF/views/admin/manage-blacklist.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading blacklist");
            request.getRequestDispatcher("/WEB-INF/views/admin/manage-blacklist.jsp").forward(request, response);
        } finally {
            if (dbSession != null) {
                dbSession.close();
            }
        }
    }
}

