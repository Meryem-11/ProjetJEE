
<%@ page contentType="text/html;charset=UTF-8" language="java"
         import="java.util.List,java.util.Locale,com.gestion.model.Article" %>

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
    List<Article> articles =
            (List<Article>) request.getAttribute("articles");

    String recherche =
            (String) request.getAttribute("recherche");

    String contextPath = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Notre catalogue - PC Store</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/style.css">
</head>

<body class="catalogue-page">

<header class="catalogue-header">

    <a href="<%= contextPath %>/catalogue"
       class="catalogue-logo">
        PC<span>STORE</span>
    </a>

    <nav class="catalogue-nav">
        <a href="<%= contextPath %>/catalogue" class="active">
            Catalogue
        </a>

        <a href="<%= contextPath %>/login">
            Mon compte
        </a>

        <a href="<%= contextPath %>/login" class="cart-link">
            Mon panier
        </a>
    </nav>

</header>

<main class="catalogue-container">

    <!-- PRESENTATION -->

    <section class="catalogue-hero">
        <div>
            <span class="catalogue-label">TECHNOLOGIE & PERFORMANCE</span>

            <h1>Trouvez le PC qui vous correspond.</h1>

            <p>
                Découvrez notre sélection d'ordinateurs portables
                et trouvez celui qui répond à vos besoins.
            </p>
        </div>
    </section>

    <!-- RECHERCHE -->

    <section class="catalogue-toolbar">

        <div>
            <h2>Nos ordinateurs</h2>
            <p>
                <%= articles != null ? articles.size() : 0 %>
                produit(s) trouvé(s)
            </p>
        </div>

        <form action="<%= contextPath %>/catalogue"
              method="get"
              class="catalogue-search">

            <input type="search"
                   name="recherche"
                   placeholder="Rechercher par nom ou marque..."
                   value="<%= recherche != null
                           ? escapeHtml(recherche) : "" %>">

            <button type="submit">Rechercher</button>

        </form>

    </section>

    <!-- PRODUITS -->

    <section class="catalogue-products">

        <% if (articles != null && !articles.isEmpty()) { %>

        <% for (Article article : articles) { %>

        <article class="catalogue-card">

            <div class="catalogue-image">

                <% if (article.getImage() != null
                        && !article.getImage().isBlank()) { %>

                <img
                        src="<%= contextPath %>/images/<%= escapeHtml(article.getImage()) %>"
                        alt="<%= escapeHtml(article.getNom()) %>">

                <% } else { %>

                <div class="catalogue-no-image">
                    Image non disponible
                </div>

                <% } %>

                <% if (article.getStock() > 0) { %>
                <span class="catalogue-stock in-stock">
                                En stock
                            </span>
                <% } else { %>
                <span class="catalogue-stock out-stock">
                                Indisponible
                            </span>
                <% } %>

            </div>

            <div class="catalogue-card-content">

                        <span class="catalogue-brand">
                            <%= escapeHtml(article.getMarque()) %>
                        </span>

                <h3>
                    <%= escapeHtml(article.getNom()) %>
                </h3>

                <p class="catalogue-description">
                    <%= escapeHtml(article.getDescription()) %>
                </p>

                <div class="catalogue-card-bottom">

                    <div>
                        <span class="price-label">Prix</span>

                        <strong class="catalogue-price">
                            <%= String.format(Locale.FRANCE,
                                    "%,.2f", article.getPrix()) %>
                            DH
                        </strong>
                    </div>

                    <span class="catalogue-stock-count">
                                Stock : <%= article.getStock() %>
                            </span>

                </div>

                <button type="button"
                        class="catalogue-add-button"
                        <%= article.getStock() <= 0
                                ? "disabled" : "" %>
                        onclick="window.location.href='<%= contextPath %>/login'">

                    <%= article.getStock() > 0
                            ? "Ajouter au panier"
                            : "Indisponible" %>

                </button>

            </div>

        </article>

        <% } %>

        <% } else { %>

        <div class="catalogue-empty">
            <h3>Aucun produit trouvé</h3>

            <p>
                Aucun ordinateur ne correspond à votre recherche.
            </p>

            <a href="<%= contextPath %>/catalogue">
                Voir tous les produits
            </a>
        </div>

        <% } %>

    </section>

</main>

<footer class="catalogue-footer">
    <p>© 2026 PC Store - Tous droits réservés.</p>
</footer>

<script src="<%= contextPath %>/js/script.js"></script>

</body>
</html>
