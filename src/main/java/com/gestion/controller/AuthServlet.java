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

@WebServlet("/login")
public class AuthServlet extends HttpServlet {

    private UtilisateurService service = new UtilisateurService();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String mdp = request.getParameter("mdp");

        Utilisateur utilisateur = service.authentifier(email, mdp);

        if (utilisateur == null) {
            request.setAttribute("erreur",
                    "Email ou mot de passe incorrect.");

            request.getRequestDispatcher(
                            "/WEB-INF/views/auth/login.jsp")
                    .forward(request, response);
            return;
        }

        HttpSession session = request.getSession();
        request.changeSessionId();

        session.setAttribute("utilisateur", utilisateur);

        if (utilisateur.getRole() == Role.ADMIN) {

            response.sendRedirect(
                    request.getContextPath() + "/utilisateurs");

        } else if (utilisateur.getRole() == Role.CLIENT) {

            response.sendRedirect(
                    request.getContextPath() + "/catalogue");

        }
    }
}