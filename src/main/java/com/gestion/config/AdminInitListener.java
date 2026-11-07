package com.gestion.config;

import com.gestion.dao.UtilisateurDAO;
import com.gestion.model.Role;
import com.gestion.model.Utilisateur;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * Au démarrage de l'application, crée le compte admin s'il n'existe pas.
 */
@WebListener
public class AdminInitListener implements ServletContextListener {

    private static final String ADMIN_EMAIL = "admin@gmail.com";
    private static final String ADMIN_MDP = "admin123";

    @Override
    public void contextInitialized(ServletContextEvent event) {
        try {
            UtilisateurDAO dao = new UtilisateurDAO();

            if (dao.trouverParEmail(ADMIN_EMAIL) == null) {
                dao.ajouter(new Utilisateur(
                        "Admin", "PCStore", ADMIN_EMAIL, ADMIN_MDP, Role.ADMIN));

                System.out.println(">>> Compte admin créé : " + ADMIN_EMAIL);
            }

        } catch (Exception e) {
            System.out.println(">>> Impossible de créer le compte admin : " + e.getMessage());
        }
    }
}