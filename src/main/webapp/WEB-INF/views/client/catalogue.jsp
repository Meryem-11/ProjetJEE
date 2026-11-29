<%@ page contentType="text/html;charset=UTF-8" language="java"
         import="java.util.*,com.gestion.model.Article,com.gestion.model.Utilisateur" %>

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
    List<Article> articles = (List<Article>) request.getAttribute("articles");
    if (articles == null) {
        articles = new ArrayList<>();
    }

    String recherche = (String) request.getAttribute("recherche");
    String contextPath = request.getContextPath();

    Utilisateur utilisateur = (Utilisateur) session.getAttribute("utilisateur");

    // Nombre d'articles dans le panier
    int nbPanier = 0;
    Object panier = session.getAttribute("panier");
    if (panier instanceof Map) {
        for (Object q : ((Map<?, ?>) panier).values()) {
            nbPanier += (Integer) q;
        }
    }

    // Message éventuel (cas sans JavaScript)
    String flash = (String) session.getAttribute("flash");
    Boolean flashOk = (Boolean) session.getAttribute("flashOk");
    session.removeAttribute("flash");
    session.removeAttribute("flashOk");

    // Liste des marques pour les filtres
    Set<String> marques = new LinkedHashSet<>();
    for (Article a : articles) {
        if (a.getMarque() != null && !a.getMarque().isBlank()) {
            marques.add(a.getMarque().trim());
        }
    }
%>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Catalogue - PC Store</title>

    <link rel="stylesheet" href="<%= contextPath %>/css/shop.css?v=3">
</head>

<body class="shop"
      data-login="<%= contextPath %>/login"
      data-inscription="<%= contextPath %>/inscription"
      data-connecte="<%= utilisateur != null %>">

<!-- ============ EN-TÊTE ============ -->
<header class="shop-header">

    <a href="<%= contextPath %>/catalogue" class="shop-logo">
        <span class="logo-mark"></span>PC<b>STORE</b>
    </a>

  <nav class="shop-nav">
      <a href="<%= contextPath %>/catalogue" class="active">Catalogue</a>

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

      <% if (utilisateur != null) { %>
      <a href="<%= contextPath %>/commandes">Mes commandes</a>
      <span class="shop-user">Bonjour, <%= escapeHtml(utilisateur.getPrenom()) %></span>
      <a href="<%= contextPath %>/logout" class="shop-logout">Déconnexion</a>
      <% } else { %>
      <a href="<%= contextPath %>/login" class="shop-logout">Se connecter</a>
      <a href="<%= contextPath %>/inscription" class="shop-signup">Créer un compte</a>
      <% } %>
  </nav>

</header>

<main class="shop-main">

    <!-- ============ HERO ============ -->
    <section class="shop-hero">

        <div class="hero-text">
            <span class="hero-tag">TECHNOLOGIE &amp; PERFORMANCE</span>
            <h1>Le PC qui <em>vous ressemble</em>.</h1>
            <p>
                Parcourez notre sélection d'ordinateurs portables,
                ajoutez vos favoris au panier en un clic.
            </p>
            <a href="#produits" class="hero-cta">Voir les produits &darr;</a>
        </div>

        <div class="hero-stats">
            <div>
                <strong><%= articles.size() %></strong>
                <span>modèles</span>
            </div>
            <div>
                <strong><%= marques.size() %></strong>
                <span>marques</span>
            </div>
        </div>

    </section>

    <!-- ============ RECHERCHE + FILTRES ============ -->
    <section class="shop-toolbar" id="produits">

        <form action="<%= contextPath %>/catalogue" method="get" class="shop-search">
            <input type="search"
                   name="recherche"
                   placeholder="Rechercher par nom ou marque..."
                   value="<%= recherche != null ? escapeHtml(recherche) : "" %>">
            <button type="submit">Rechercher</button>
        </form>

        <div class="chips">
            <button type="button" class="chip active" data-marque="all">Toutes</button>

            <% for (String m : marques) { %>
            <button type="button" class="chip"
                    data-marque="<%= escapeHtml(m.toLowerCase()) %>"><%= escapeHtml(m) %></button>
            <% } %>
        </div>

        <p class="shop-count">
            <strong id="countValue"><%= articles.size() %></strong> produit(s)
        </p>

    </section>

    <!-- ============ PRODUITS ============ -->
    <section class="shop-grid">

        <%
            int i = 0;
            for (Article article : articles) {
                int stock = article.getStock();
                String marque = article.getMarque() == null ? "" : article.getMarque().trim().toLowerCase();
        %>

        <article class="card" style="--i:<%= i++ %>" data-marque="<%= escapeHtml(marque) %>">

            <div class="card-media">

                <% if (stock <= 0) { %>
                <span class="badge badge-out">Rupture</span>
                <% } else if (stock <= 3) { %>
                <span class="badge badge-low">Plus que <%= stock %></span>
                <% } else { %>
                <span class="badge badge-ok">En stock</span>
                <% } %>

                <% if (article.getImage() != null && !article.getImage().isBlank()) { %>
                <img loading="lazy"
                     src="<%= contextPath %>/images/<%= escapeHtml(article.getImage()) %>"
                     alt="<%= escapeHtml(article.getNom()) %>">
                <% } else { %>
                <div class="no-image">💻</div>
                <% } %>

            </div>

            <div class="card-body">

                <span class="card-brand"><%= escapeHtml(article.getMarque()) %></span>

                <h3><%= escapeHtml(article.getNom()) %></h3>

                <p class="card-desc"><%= escapeHtml(article.getDescription()) %></p>

                <div class="card-foot">

                    <div class="card-price">
                        <small>Prix</small>
                        <strong>
                            <%= String.format(Locale.FRANCE, "%,.2f", article.getPrix()) %>
                            <span>DH</span>
                        </strong>
                    </div>

                    <form method="post"
                          action="<%= contextPath %>/panier"
                          class="js-add-form">

                        <input type="hidden" name="action" value="ajouter">
                        <input type="hidden" name="id" value="<%= article.getId() %>">

                        <button type="submit" class="btn-add" <%= stock <= 0 ? "disabled" : "" %>>
                            <span class="plus">+</span>
                            <%= stock > 0 ? "Ajouter" : "Indisponible" %>
                        </button>

                    </form>

                </div>

            </div>

        </article>

        <% } %>

        <% if (articles.isEmpty()) { %>
        <div class="empty">
            <div class="empty-icon">🔍</div>
            <h3>Aucun produit trouvé</h3>
            <p>Aucun ordinateur ne correspond à votre recherche.</p>
            <a href="<%= contextPath %>/catalogue">Voir tous les produits</a>
        </div>
        <% } %>

        <div class="empty" id="filterEmpty" hidden>
            <div class="empty-icon">🔍</div>
            <h3>Aucun produit pour cette marque</h3>
        </div>

    </section>

</main>

<footer class="shop-footer">
    <p>© 2026 PC Store - Tous droits réservés.</p>
</footer>

<!-- Message flottant -->
<div id="toast" class="toast" role="status" aria-live="polite"
     data-flash="<%= flash != null ? escapeHtml(flash) : "" %>"
     data-ok="<%= flashOk != null && flashOk %>"></div>

<script src="<%= contextPath %>/js/shop.js?v=2"></script>

</body>
</html>