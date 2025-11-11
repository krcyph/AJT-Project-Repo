package com.phishguard.util;

import com.phishguard.model.*;
import org.hibernate.SessionFactory;
import org.hibernate.cfg.Configuration;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class HibernateUtil {

    private static final Logger logger = LoggerFactory.getLogger(HibernateUtil.class);
    private static SessionFactory sessionFactory;

    static {
        try {
            logger.info("Initializing Hibernate SessionFactory...");

            // Create the SessionFactory from hibernate.cfg.xml
            Configuration configuration = new Configuration();
            configuration.configure("hibernate.cfg.xml");

            // Register entity classes
            configuration.addAnnotatedClass(User.class);
            configuration.addAnnotatedClass(Report.class);
            configuration.addAnnotatedClass(DomainBlacklist.class);
            configuration.addAnnotatedClass(LoginAttempt.class);

            sessionFactory = configuration.buildSessionFactory();

            logger.info("Hibernate SessionFactory created successfully!");

        } catch (Throwable ex) {
            logger.error("Initial SessionFactory creation failed.", ex);
            throw new ExceptionInInitializerError(ex);
        }
    }

    public static SessionFactory getSessionFactory() {
        return sessionFactory;
    }

    public static void shutdown() {
        if (sessionFactory != null) {
            logger.info("Shutting down Hibernate SessionFactory...");
            sessionFactory.close();
        }
    }
}

