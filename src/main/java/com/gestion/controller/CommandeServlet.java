package com.gestion.controller;

import com.gestion.model.Commande;
import com.gestion.model.Utilisateur;
import com.gestion.service.CommandeService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Commandes du client connecté.
 * GET  /commandes : liste de mes commandes
 * POST /commandes : action = valider (le panier devient une commande)
 *                   action = annuler (id = numéro de la commande)
 */
@WebServlet("/commandes")
public class CommandeServlet extends HttpServlet {

    private final CommandeService service = new CommandeService();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        Utilisateur utilisateur = utilisateurConnecte(request.getSession(false));

        if (utilisateur == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        request.setAttribute("commandes",
                service.listerMesCommandes(utilisateur.getId()));

        request.getRequestDispatcher("/WEB-INF/views/client/commandes.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        Utilisateur utilisateur = utilisateurConnecte(session);

        if (utilisateur == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");

        // En cas d'erreur sur "valider", on retourne au panier
        String suite = "valider".equals(action) ? "/panier" : "/commandes";

        String message;
        boolean ok = true;

        try {
            if ("valider".equals(action)) {

                Map<Long, Integer> panier = lirePanier(session);

                // Copie du panier : on ne le vide qu'après le succès de la commande
                Commande commande = service.passerCommande(
                        utilisateur.getId(), new LinkedHashMap<>(panier));

                panier.clear();

                message = "Commande n° " + commande.getId()
                        + " enregistrée. Merci pour votre achat !";
                suite = "/commandes";

            } else if ("annuler".equals(action)) {

                service.annuler(lireId(request), utilisateur.getId());

                message = "Commande annulée. Les articles ont été remis en stock.";

            } else {
                throw new IllegalArgumentException("Action inconnue.");
            }

        } catch (IllegalArgumentException e) {
            ok = false;
            message = e.getMessage();

        } catch (Exception e) {
            log("Erreur lors du traitement d'une commande.", e);
            ok = false;
            message = "Une erreur est survenue. Réessayez.";
        }

        // Message affiché sur la page suivante (toast)
        session.setAttribute("flash", message);
        session.setAttribute("flashOk", ok);

        response.sendRedirect(request.getContextPath() + suite);
    }

    // ---------------------------------------------------------------
    // Outils
    // ---------------------------------------------------------------
    private Utilisateur utilisateurConnecte(HttpSession session) {
        if (session == null) {
            return null;
        }
        return (Utilisateur) session.getAttribute("utilisateur");
    }

    @SuppressWarnings("unchecked")
    private Map<Long, Integer> lirePanier(HttpSession session) {

        Map<Long, Integer> panier = (Map<Long, Integer>) session.getAttribute("panier");

        if (panier == null) {
            panier = new LinkedHashMap<>();
            session.setAttribute("panier", panier);
        }

        return panier;
    }

    private Long lireId(HttpServletRequest request) {
        try {
            return Long.valueOf(request.getParameter("id"));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Commande invalide.");
        }
    }
}