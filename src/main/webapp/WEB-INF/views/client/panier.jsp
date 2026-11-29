<%@ page contentType="text/html;charset=UTF-8" language="java"
         import="java.util.*,com.gestion.model.Article,com.gestion.model.Utilisateur,com.gestion.controller.PanierServlet.LignePanier" %>

<%!
    private String escapeHtml(Object value) {
        if (value == null) return "";

        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    String contextPath = request.getContextPath();

    List<LignePanier> lignes = (List<LignePanier>) request.getAttribute("lignes");
    if (lignes == null) {
        lignes = new ArrayList<>();
    }

    double total = request.getAttribute("total") != null
            ? (Double) request.getAttribute("total") : 0;

    int nbArticles = request.getAttribute("nbArticles") != null
            ? (Integer) request.getAttribute("nbArticles") : 0;

    Utilisateur utilisateur = (Utilisateur) session.getAttribute("utilisateur");

    String flash = (String) session.getAttribute("flash");
    Boolean flashOk = (Boolean) session.getAttribute("flashOk");
    session.removeAttribute("flash");
    session.removeAttribute("flashOk");
%>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Mon panier - PC Store</title>

    <link rel="stylesheet" href="<%= contextPath %>/css/shop.css?v=3">
</head>

<body class="shop" data-login="<%= contextPath %>/login">

<header class="shop-header">

    <a href="<%= contextPath %>/catalogue" class="shop-logo">
        <span class="logo-mark"></span>PC<b>STORE</b>
    </a>

    <nav class="shop-nav">
        <a href="<%= contextPath %>/catalogue">Catalogue</a>
        <a href="<%= contextPath %>/commandes">Mes commandes</a>
        <a href="<%= contextPath %>/panier" id="cartLink" class="shop-cart active">
            <svg viewBox="0 0 24 24" aria-hidden="true">
                <circle cx="9" cy="21" r="1"/>
                <circle cx="20" cy="21" r="1"/>
                <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>
            </svg>
            Panier
            <span id="cartBadge"
                  class="cart-badge <%= nbArticles == 0 ? "is-empty" : "" %>"><%= nbArticles %></span>
        </a>

        <% if (utilisateur != null) { %>
        <span class="shop-user">Bonjour, <%= escapeHtml(utilisateur.getPrenom()) %></span>
        <% } %>
        <a href="<%= contextPath %>/logout" class="shop-logout">Déconnexion</a>
    </nav>

</header>

<main class="shop-main">

    <div class="page-title">
        <h1>Mon panier</h1>
        <p><%= nbArticles %> article(s)</p>
    </div>

    <% if (lignes.isEmpty()) { %>

    <div class="empty">
        <div class="empty-icon">🛒</div>
        <h3>Votre panier est vide</h3>
        <p>Ajoutez des ordinateurs depuis le catalogue.</p>
        <a href="<%= contextPath %>/catalogue">Découvrir le catalogue</a>
    </div>

    <% } else { %>

    <div class="cart-layout">

        <!-- Lignes du panier -->
        <section class="cart-list">

            <% for (LignePanier ligne : lignes) {
                Article a = ligne.getArticle();
                int q = ligne.getQuantite();
            %>

            <article class="cart-line">

                <div class="cart-thumb">
                    <% if (a.getImage() != null && !a.getImage().isBlank()) { %>
                    <img src="<%= contextPath %>/images/<%= escapeHtml(a.getImage()) %>"
                         alt="<%= escapeHtml(a.getNom()) %>">
                    <% } else { %>
                    <span>💻</span>
                    <% } %>
                </div>

                <div class="cart-info">
                    <span class="card-brand"><%= escapeHtml(a.getMarque()) %></span>
                    <h3><%= escapeHtml(a.getNom()) %></h3>
                    <p class="cart-unit">
                        <%= String.format(Locale.FRANCE, "%,.2f", a.getPrix()) %> DH / unité
                    </p>
                </div>

                <form method="post" action="<%= contextPath %>/panier" class="qty">
                    <input type="hidden" name="action" value="modifier">
                    <input type="hidden" name="id" value="<%= a.getId() %>">

                    <button type="submit" name="quantite" value="<%= q - 1 %>"
                            aria-label="Diminuer la quantité">&minus;</button>

                    <span><%= q %></span>

                    <button type="submit" name="quantite" value="<%= q + 1 %>"
                            aria-label="Augmenter la quantité"
                            <%= q >= a.getStock() ? "disabled" : "" %>>+</button>
                </form>

                <strong class="cart-sub">
                    <%= String.format(Locale.FRANCE, "%,.2f", ligne.getSousTotal()) %> DH
                </strong>

                <form method="post" action="<%= contextPath %>/panier">
                    <input type="hidden" name="action" value="retirer">
                    <input type="hidden" name="id" value="<%= a.getId() %>">
                    <button type="submit" class="cart-remove"
                            aria-label="Retirer du panier" title="Retirer">&times;</button>
                </form>

            </article>

            <% } %>

        </section>

        <!-- Récapitulatif -->
        <aside class="cart-summary">

            <h2>Récapitulatif</h2>

            <div class="sum-row">
                <span>Articles</span>
                <strong><%= nbArticles %></strong>
            </div>

            <div class="sum-row sum-total">
                <span>Total</span>
                <strong><%= String.format(Locale.FRANCE, "%,.2f", total) %> DH</strong>
            </div>

            <form method="post" action="<%= contextPath %>/commandes"
                  onsubmit="return confirm('Confirmer votre commande ?');">
                <input type="hidden" name="action" value="valider">
                <button type="submit" class="btn-order">Passer la commande</button>
            </form>

            <form method="post" action="<%= contextPath %>/panier"
                  onsubmit="return confirm('Vider tout le panier ?');">
                <input type="hidden" name="action" value="vider">
                <button type="submit" class="btn-clear">Vider le panier</button>
            </form>

            <a href="<%= contextPath %>/catalogue" class="btn-continue">&larr; Continuer mes achats</a>

        </aside>

    </div>

    <% } %>

</main>

<footer class="shop-footer">
    <p>© 2026 PC Store - Tous droits réservés.</p>
</footer>

<div id="toast" class="toast" role="status" aria-live="polite"
     data-flash="<%= flash != null ? escapeHtml(flash) : "" %>"
     data-ok="<%= flashOk != null && flashOk %>"></div>

<script src="<%= contextPath %>/js/shop.js?v=2"></script>

</body>
</html>