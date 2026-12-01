<%@ page contentType="text/html;charset=UTF-8" language="java"
         import="java.util.*,java.time.format.DateTimeFormatter,com.gestion.model.Commande,com.gestion.model.LigneDeCommande,com.gestion.model.StatutCommande,com.gestion.model.Utilisateur" %>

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
    StatutCommande[] etapes = {
            StatutCommande.EN_ATTENTE, StatutCommande.CONFIRMEE,
            StatutCommande.EXPEDIEE, StatutCommande.LIVREE
    };
    List<Commande> commandes = (List<Commande>) request.getAttribute("commandes");
    if (commandes == null) {
        commandes = new ArrayList<>();
    }

    Utilisateur utilisateur = (Utilisateur) session.getAttribute("utilisateur");

    DateTimeFormatter format = DateTimeFormatter.ofPattern("dd/MM/yyyy 'à' HH:mm");

    // Nombre d'articles dans le panier (pour le compteur)
    int nbPanier = 0;
    Object panier = session.getAttribute("panier");
    if (panier instanceof Map) {
        for (Object q : ((Map<?, ?>) panier).values()) {
            nbPanier += (Integer) q;
        }
    }

    // Message éventuel (commande enregistrée, annulée, erreur...)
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

    <title>Mes commandes - PC Store</title>

    <link rel="stylesheet" href="<%= contextPath %>/css/shop.css?v=7">
</head>

<body class="shop" data-login="<%= contextPath %>/login">

<header class="shop-header">

    <a href="<%= contextPath %>/catalogue" class="shop-logo">
        <span class="logo-mark"></span>PC<b>STORE</b>
    </a>

    <nav class="shop-nav">
        <a href="<%= contextPath %>/catalogue">Catalogue</a>

        <a href="<%= contextPath %>/panier" id="cartLink" class="shop-cart">
            <svg viewBox="0 0 24 24" aria-hidden="true">
                <circle cx="9" cy="21" r="1"/>
                <circle cx="20" cy="21" r="1"/>
                <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>
            </svg>
            Panier
            <span id="cartBadge"
                  class="cart-badge <%= nbPanier == 0 ? "is-empty" : "" %>"><%= nbPanier %></span>
        </a>

        <a href="<%= contextPath %>/commandes" class="active">Mes commandes</a>

        <% if (utilisateur != null) { %>
        <span class="shop-user">Bonjour, <%= escapeHtml(utilisateur.getPrenom()) %></span>
        <% } %>
        <a href="<%= contextPath %>/logout" class="shop-logout">Déconnexion</a>
    </nav>

</header>

<main class="shop-main">

    <div class="page-title">
        <h1>Mes commandes</h1>
        <p><%= commandes.size() %> commande(s)</p>
    </div>

    <% if (commandes.isEmpty()) { %>

    <div class="empty">
        <div class="empty-icon">🧾</div>
        <h3>Vous n'avez pas encore de commande</h3>
        <p>Vos commandes apparaîtront ici après validation de votre panier.</p>
        <a href="<%= contextPath %>/catalogue">Découvrir le catalogue</a>
    </div>

    <% } else { %>

    <section class="order-list">

        <% for (Commande c : commandes) { %>

        <article class="order-card">

            <div class="order-head">
                <% if (c.getStatut() == StatutCommande.ANNULEE) { %>

                <div class="track-cancel">
                    Cette commande a été annulée. Les articles ont été remis en stock.
                </div>

                <% } else { %>

                <ol class="track">
                    <% for (int i = 0; i < etapes.length; i++) {
                        int pos = c.getStatut().ordinal();
                        boolean fait = c.getStatut() == StatutCommande.LIVREE || i < pos;
                        String etat = fait ? "done" : (i == pos ? "current" : ""); %>
                    <li class="track-step <%= etat %>">
                        <span class="track-dot"><%= fait ? "✓" : String.valueOf(i + 1) %></span>
                        <span class="track-label"><%= etapes[i].getLibelle() %></span>
                    </li>
                    <% } %>
                </ol>

                <% } %>
                <div>
                    <span class="order-id">Commande n° <%= c.getId() %></span>
                    <span class="order-date"><%= c.getDateCmd().format(format) %></span>
                </div>

                <span class="order-status st-<%= c.getStatut().name() %>">
                    <%= escapeHtml(c.getStatut().getLibelle()) %>
                </span>
            </div>

            <div class="order-table-wrap">
                <table class="order-lines">
                    <thead>
                    <tr>
                        <th>Article</th>
                        <th class="num">Prix unitaire</th>
                        <th class="num">Quantité</th>
                        <th class="num">Sous-total</th>
                    </tr>
                    </thead>
                    <tbody>

                    <% for (LigneDeCommande l : c.getLignes()) { %>
                    <tr>
                        <td>
                            <strong><%= escapeHtml(l.getArticle().getNom()) %></strong>
                            <span class="order-brand"><%= escapeHtml(l.getArticle().getMarque()) %></span>
                        </td>
                        <td class="num">
                            <%= String.format(Locale.FRANCE, "%,.2f", l.getPrixUnitaire()) %> DH
                        </td>
                        <td class="num"><%= l.getQuantite() %></td>
                        <td class="num">
                            <%= String.format(Locale.FRANCE, "%,.2f", l.getSousTotal()) %> DH
                        </td>
                    </tr>
                    <% } %>

                    </tbody>
                </table>
            </div>

            <div class="order-foot">

                <div class="order-total">
                    Total
                    <strong><%= String.format(Locale.FRANCE, "%,.2f", c.getTotal()) %> DH</strong>
                </div>

                <% if (c.getStatut() == StatutCommande.EN_ATTENTE) { %>
                <form method="post" action="<%= contextPath %>/commandes"
                      onsubmit="return confirm('Annuler cette commande ?');">
                    <input type="hidden" name="action" value="annuler">
                    <input type="hidden" name="id" value="<%= c.getId() %>">
                    <button type="submit" class="btn-cancel">Annuler la commande</button>
                </form>
                <% } %>

            </div>

        </article>

        <% } %>

    </section>

    <% } %>

</main>

<footer class="shop-footer">
    <p>© 2026 PC Store - Tous droits réservés.</p>
</footer>

<div id="toast" class="toast" role="status" aria-live="polite"
     data-flash="<%= flash != null ? escapeHtml(flash) : "" %>"
     data-ok="<%= flashOk != null && flashOk %>"></div>

<script src="<%= contextPath %>/js/shop.js"></script>

</body>
</html>