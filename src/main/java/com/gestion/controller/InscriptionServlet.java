package com.gestion.controller;

import com.gestion.model.Role;
import com.gestion.model.Utilisateur;
import com.gestion.service.UtilisateurService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/inscription")
public class InscriptionServlet extends HttpServlet {

    private final UtilisateurService service = new UtilisateurService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/WEB-INF/views/auth/inscription.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String nom = valeur(request, "nom");
        String prenom = valeur(request, "prenom");
        String email = valeur(request, "email");
        String mdp = valeur(request, "mdp");
        String confirmation = valeur(request, "confirmation");

        try {
            if (!mdp.equals(confirmation)) {
                throw new IllegalArgumentException(
                        "Les mots de passe ne correspondent pas.");
            }

            // Le rôle est toujours CLIENT : on ne le lit jamais depuis le formulaire
            service.ajouter(nom, prenom, email, mdp, Role.CLIENT);

            // Connexion automatique puis accès à la page d'accueil (catalogue)
            Utilisateur utilisateur = service.authentifier(email, mdp);

            HttpSession session = request.getSession();
            request.changeSessionId();
            session.setAttribute("utilisateur", utilisateur);

            response.sendRedirect(request.getContextPath() + "/catalogue");

        } catch (IllegalArgumentException e) {
            request.setAttribute("erreur", e.getMessage());
            request.setAttribute("nom", nom);
            request.setAttribute("prenom", prenom);
            request.setAttribute("email", email);
            request.getRequestDispatcher("/WEB-INF/views/auth/inscription.jsp")
                    .forward(request, response);
        }
    }

    // Évite les null et les espaces inutiles
    private String valeur(HttpServletRequest request, String nomChamp) {
        String v = request.getParameter(nomChamp);
        return v == null ? "" : v.trim();
    }
}