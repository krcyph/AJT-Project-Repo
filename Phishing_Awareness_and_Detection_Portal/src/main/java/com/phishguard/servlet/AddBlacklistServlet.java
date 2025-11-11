package com.phishguard.servlet;

import com.phishguard.model.DomainBlacklist;
import com.phishguard.model.User;
import com.phishguard.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/admin/add-blacklist")
public class AddBlacklistServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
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

        String domain = request.getParameter("domain");
        String reason = request.getParameter("reason");
        Long userId = (Long) session.getAttribute("userId");

        Session dbSession = null;
        Transaction transaction = null;

        try {
            dbSession = HibernateUtil.getSessionFactory().openSession();
            transaction = dbSession.beginTransaction();

            // Check if domain already exists
            Long count = dbSession.createQuery(
                "SELECT COUNT(d) FROM DomainBlacklist d WHERE d.domain = :domain AND d.isActive = true", Long.class)
                .setParameter("domain", domain.toLowerCase())
                .uniqueResult();

            if (count > 0) {
                response.sendRedirect(request.getContextPath() +
                    "/admin/manage-blacklist?error=" + java.net.URLEncoder.encode("Domain already exists in blacklist", "UTF-8"));
                return;
            }

            User admin = dbSession.get(User.class, userId);

            DomainBlacklist blacklist = new DomainBlacklist();
            blacklist.setDomain(domain.toLowerCase());
            blacklist.setReason(reason);
            blacklist.setAddedBy(admin);
            blacklist.setIsActive(true);

            dbSession.save(blacklist);
            transaction.commit();

            response.sendRedirect(request.getContextPath() +
                "/admin/manage-blacklist?success=" + java.net.URLEncoder.encode("Domain added to blacklist successfully", "UTF-8"));

        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() +
                "/admin/manage-blacklist?error=" + java.net.URLEncoder.encode("Failed to add domain to blacklist", "UTF-8"));
        } finally {
            if (dbSession != null) {
                dbSession.close();
            }
        }
    }
}

