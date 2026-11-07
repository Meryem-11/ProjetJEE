package com.gestion.controller;

import com.gestion.model.Article;
import com.gestion.service.ArticleService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Panier du client, stocké en session : Map (idArticle -> quantité).
 * Actions POST : ajouter, modifier, retirer, vider.
 */
@WebServlet("/panier")
public class PanierServlet extends HttpServlet {

    private final ArticleService articleService = new ArticleService();

    // Une ligne du panier (article + quantité), utilisée par panier.jsp
    public static class LignePanier {

        private final Article article;
        private final int quantite;

        public LignePanier(Article article, int quantite) {
            this.article = article;
            this.quantite = quantite;
        }

        public Article getArticle() { return article; }

        public int getQuantite() { return quantite; }

        public double getSousTotal() {
            return article.getPrix() * quantite;
        }
    }

    // ---------------------------------------------------------------
    // GET : afficher le panier
    // ---------------------------------------------------------------
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (!estConnecte(session)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Map<Long, Integer> panier = lirePanier(session);

        List<LignePanier> lignes = new ArrayList<>();
        double total = 0;

        Iterator<Map.Entry<Long, Integer>> it = panier.entrySet().iterator();

        while (it.hasNext()) {
            Map.Entry<Long, Integer> entree = it.next();
            Article article = articleService.trouverParId(entree.getKey());

            // Article supprimé par l'admin entre-temps
            if (article == null) {
                it.remove();
                continue;
            }

            LignePanier ligne = new LignePanier(article, entree.getValue());
            lignes.add(ligne);
            total += ligne.getSousTotal();
        }

        request.setAttribute("lignes", lignes);
        request.setAttribute("total", total);
        request.setAttribute("nbArticles", compter(panier));

        request.getRequestDispatcher("/WEB-INF/views/client/panier.jsp")
                .forward(request, response);
    }

    // ---------------------------------------------------------------
    // POST : ajouter / modifier / retirer / vider
    // ---------------------------------------------------------------
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        // Requête envoyée par fetch() (ajout sans recharger la page)
        boolean ajax = "fetch".equals(request.getHeader("X-Requested-With"));

        if (!estConnecte(session)) {
            if (ajax) {
                repondreJson(response, HttpServletResponse.SC_UNAUTHORIZED,
                        false, 0, "Connectez-vous pour ajouter au panier.");
            } else {
                response.sendRedirect(request.getContextPath() + "/login");
            }
            return;
        }

        Map<Long, Integer> panier = lirePanier(session);
        String action = request.getParameter("action");

        boolean ok = true;
        String message;

        try {
            if ("ajouter".equals(action)) {
                message = ajouter(panier, lireId(request));

            } else if ("modifier".equals(action)) {
                message = modifier(panier, lireId(request), request.getParameter("quantite"));

            } else if ("retirer".equals(action)) {
                panier.remove(lireId(request));
                message = "Article retiré du panier.";

            } else if ("vider".equals(action)) {
                panier.clear();
                message = "Panier vidé.";

            } else {
                throw new IllegalArgumentException("Action inconnue.");
            }

        } catch (IllegalArgumentException e) {
            ok = false;
            message = e.getMessage();
        }

        if (ajax) {
            repondreJson(response, HttpServletResponse.SC_OK,
                    ok, compter(panier), message);
            return;
        }

        // Sans JavaScript : message affiché au prochain chargement de page
        session.setAttribute("flash", message);
        session.setAttribute("flashOk", ok);

        String suite = "ajouter".equals(action) ? "/catalogue" : "/panier";
        response.sendRedirect(request.getContextPath() + suite);
    }

    // ---------------------------------------------------------------
    // Logique du panier
    // ---------------------------------------------------------------
    private String ajouter(Map<Long, Integer> panier, Long id) {

        Article article = articleService.trouverParId(id);

        if (article == null) {
            throw new IllegalArgumentException("Article introuvable.");
        }

        int actuel = panier.getOrDefault(id, 0);

        if (article.getStock() <= 0) {
            throw new IllegalArgumentException("Cet article est en rupture de stock.");
        }

        if (actuel + 1 > article.getStock()) {
            throw new IllegalArgumentException("Stock maximum atteint pour cet article.");
        }

        panier.put(id, actuel + 1);

        return "« " + article.getNom() + " » ajouté au panier.";
    }

    private String modifier(Map<Long, Integer> panier, Long id, String quantiteTexte) {

        int quantite;

        try {
            quantite = Integer.parseInt(quantiteTexte);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Quantité invalide.");
        }

        // Quantité 0 (ou moins) = on retire la ligne
        if (quantite <= 0) {
            panier.remove(id);
            return "Article retiré du panier.";
        }

        Article article = articleService.trouverParId(id);

        if (article == null) {
            panier.remove(id);
            throw new IllegalArgumentException("Article introuvable.");
        }

        if (quantite > article.getStock()) {
            throw new IllegalArgumentException(
                    "Quantité supérieure au stock disponible (" + article.getStock() + ").");
        }

        panier.put(id, quantite);

        return "Quantité mise à jour.";
    }

    // ---------------------------------------------------------------
    // Outils
    // ---------------------------------------------------------------
    private boolean estConnecte(HttpSession session) {
        return session != null && session.getAttribute("utilisateur") != null;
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

    private int compter(Map<Long, Integer> panier) {
        int total = 0;
        for (int quantite : panier.values()) {
            total += quantite;
        }
        return total;
    }

    private Long lireId(HttpServletRequest request) {
        try {
            return Long.valueOf(request.getParameter("id"));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Article invalide.");
        }
    }

    private void repondreJson(HttpServletResponse response, int status,
                              boolean ok, int count, String message)
            throws IOException {

        String texte = message.replace("\\", "\\\\").replace("\"", "\\\"");

        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write(
                "{\"ok\":" + ok + ",\"count\":" + count
                        + ",\"message\":\"" + texte + "\"}");
    }
}