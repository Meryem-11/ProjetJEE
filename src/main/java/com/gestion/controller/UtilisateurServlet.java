package com.gestion.controller;

import com.gestion.model.Role;
import com.gestion.service.UtilisateurService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/utilisateurs")
public class UtilisateurServlet extends HttpServlet {

    private UtilisateurService service = new UtilisateurService();


    // Afficher la liste (et pré-remplir le formulaire si on modifie)
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");
        if (id != null) {
            request.setAttribute("utilisateurEdite", service.trouverParId(Long.valueOf(id)));
        }
        afficherListe(request, response);
    }

    // Ajouter, modifier ou supprimer
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            if ("ajouter".equals(action)) {
                service.ajouter(
                        request.getParameter("nom"),
                        request.getParameter("prenom"),
                        request.getParameter("email"),
                        request.getParameter("mdp"),
                        Role.valueOf(request.getParameter("role")));

            } else if ("modifier".equals(action)) {
                service.modifier(
                        Long.valueOf(request.getParameter("id")),
                        request.getParameter("nom"),
                        request.getParameter("prenom"),
                        request.getParameter("email"),
                        request.getParameter("mdp"),
                        Role.valueOf(request.getParameter("role")));

            } else if ("supprimer".equals(action)) {
                service.supprimer(Long.valueOf(request.getParameter("id")));
            }

            response.sendRedirect(request.getContextPath() + "/utilisateurs");

        } catch (IllegalArgumentException e) {
            request.setAttribute("erreur", e.getMessage());
            afficherListe(request, response);
        }
    }

    private void afficherListe(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("utilisateurs", service.listerTous());
        request.setAttribute("roles", Role.values());

        request.getRequestDispatcher("/WEB-INF/views/admin/utilisateurs.jsp")
                .forward(request, response);
    }
}