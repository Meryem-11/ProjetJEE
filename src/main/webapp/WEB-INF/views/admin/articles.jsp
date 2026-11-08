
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

    Article articleEdite =
            (Article) request.getAttribute("articleEdite");

    String erreur = (String) request.getAttribute("erreur");

    boolean modeModification = articleEdite != null;

    String contextPath = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Gestion des articles</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/style.css">
</head>

<body class="articles-page">

<div class="articles-container">

    <!-- En-tete -->
    <header class="articles-header">
        <div>
        <a href="<%= contextPath %>/admin"
           style="display:inline-block;margin-bottom:10px;font-size:13px;font-weight:600;color:#52647a;text-decoration:none;">
            &larr; Tableau de bord
        </a><br>
            <span class="articles-subtitle">ESPACE ADMINISTRATION</span>
            <h1>Gestion des articles</h1>
            <p>Gérez votre catalogue de PC et vos produits.</p>
        </div>

        <a href="<%= contextPath %>/logout"
           class="articles-logout">
            Déconnexion
        </a>
    </header>

    <!-- Message d'erreur -->
    <% if (erreur != null) { %>
    <div class="articles-alert">
        <%= escapeHtml(erreur) %>
    </div>
    <% } %>

    <!-- Statistiques -->
    <section class="articles-stats">

        <div class="stat-card">
            <div class="stat-icon blue">P</div>
            <div>
                <span>Total des produits</span>
                <strong><%= articles != null ? articles.size() : 0 %></strong>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon green">S</div>
            <div>
                <span>Produits en stock</span>
                <strong>
                    <%
                        int totalStock = 0;

                        if (articles != null) {
                            for (Article a : articles) {
                                totalStock += a.getStock();
                            }
                        }
                    %>
                    <%= totalStock %>
                </strong>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon orange">!</div>
            <div>
                <span>Ruptures de stock</span>
                <strong>
                    <%
                        int ruptures = 0;

                        if (articles != null) {
                            for (Article a : articles) {
                                if (a.getStock() == 0) {
                                    ruptures++;
                                }
                            }
                        }
                    %>
                    <%= ruptures %>
                </strong>
            </div>
        </div>

    </section>

    <!-- Formulaire d'ajout / modification -->
    <section class="article-form-section">

        <div class="section-heading">
            <div>
                <span class="articles-subtitle">
                    <%= modeModification ? "MODIFICATION" : "NOUVEAU PRODUIT" %>
                </span>

                <h2>
                    <%= modeModification
                            ? "Modifier un PC"
                            : "Ajouter un nouveau PC" %>
                </h2>
            </div>
        </div>

        <form method="post"
              action="<%= contextPath %>/articles"
              enctype="multipart/form-data"
              class="article-form">

            <input type="hidden"
                   name="action"
                   value="<%= modeModification ? "modifier" : "ajouter" %>">

            <% if (modeModification) { %>
            <input type="hidden"
                   name="id"
                   value="<%= articleEdite.getId() %>">
            <% } %>

            <div class="form-grid">

                <div class="form-group">
                    <label for="nom">Nom du PC *</label>

                    <input type="text"
                           id="nom"
                           name="nom"
                           placeholder="Ex : ThinkPad E14"
                           value="<%= modeModification
                                   ? escapeHtml(articleEdite.getNom()) : "" %>"
                           required>
                </div>

                <div class="form-group">
                    <label for="marque">Marque *</label>

                    <input type="text"
                           id="marque"
                           name="marque"
                           placeholder="Ex : Lenovo"
                           value="<%= modeModification
                                   ? escapeHtml(articleEdite.getMarque()) : "" %>"
                           required>
                </div>

                <div class="form-group">
                    <label for="prix">Prix (DH) *</label>

                    <input type="number"
                           id="prix"
                           name="prix"
                           min="0.01"
                           step="0.01"
                           placeholder="Ex : 8500"
                           value="<%= modeModification
                                   ? articleEdite.getPrix() : "" %>"
                           required>
                </div>

                <div class="form-group">
                    <label for="stock">Quantité en stock *</label>

                    <input type="number"
                           id="stock"
                           name="stock"
                           min="0"
                           step="1"
                           placeholder="Ex : 10"
                           value="<%= modeModification
                                   ? articleEdite.getStock() : "" %>"
                           required>
                </div>

                <div class="form-group full-width">
                    <label for="description">Description</label>

                    <textarea id="description"
                              name="description"
                              rows="4"
                              placeholder="Décrivez les caractéristiques du PC..."><%= modeModification
                            ? escapeHtml(articleEdite.getDescription()) : "" %></textarea>
                </div>

                <div class="form-group full-width">
                    <label for="image">Photo du PC</label>

                    <div class="image-upload-area">

                        <div class="image-preview-container">
                            <img id="imagePreview"
                                 src="<%= modeModification
                                         && articleEdite.getImage() != null
                                         && !articleEdite.getImage().isBlank()
                                         ? contextPath + "/images/" + escapeHtml(articleEdite.getImage())
                                         : "" %>"
                                 alt="Aperçu du produit"
                                 class="<%= modeModification
                                         && articleEdite.getImage() != null
                                         && !articleEdite.getImage().isBlank()
                                         ? "preview-visible" : "preview-hidden" %>">

                            <div id="imagePlaceholder"
                                 class="<%= modeModification
                                         && articleEdite.getImage() != null
                                         && !articleEdite.getImage().isBlank()
                                         ? "preview-hidden" : "preview-placeholder" %>">
                                <span>+</span>
                                <p>Aperçu de la photo</p>
                            </div>
                        </div>

                        <div class="image-upload-info">
                            <input type="file"
                                   id="image"
                                   name="image"
                                   accept="image/jpeg,image/png,image/webp"
                                <%= modeModification ? "" : "required" %>>

                            <small>
                                Formats acceptés : JPG, PNG, WEBP.
                                Taille maximale : 5 Mo.
                            </small>

                            <% if (modeModification) { %>
                            <small>
                                Laissez vide pour conserver la photo actuelle.
                            </small>
                            <% } %>
                        </div>

                    </div>
                </div>

            </div>

            <div class="form-actions">

                <% if (modeModification) { %>
                <a href="<%= contextPath %>/articles"
                   class="btn-cancel">
                    Annuler
                </a>
                <% } %>

                <button type="submit" class="btn-submit">
                    <%= modeModification
                            ? "Enregistrer les modifications"
                            : "Ajouter le PC" %>
                </button>

            </div>

        </form>

    </section>

    <!-- Liste des produits -->
    <section class="article-list-section">

        <div class="section-heading">
            <div>
                <span class="articles-subtitle">INVENTAIRE</span>
                <h2>Liste des PC</h2>
            </div>

            <form method="get"
                  action="<%= contextPath %>/articles"
                  class="article-search">

                <input type="search"
                       name="recherche"
                       placeholder="Rechercher un PC..."
                       value="<%= request.getAttribute("recherche") != null
                               ? escapeHtml(request.getAttribute("recherche")) : "" %>">

                <button type="submit">Rechercher</button>
            </form>
        </div>

        <div class="table-responsive">

            <table class="articles-table">

                <thead>
                <tr>
                    <th>Produit</th>
                    <th>Marque</th>
                    <th>Prix</th>
                    <th>Stock</th>
                    <th>Disponibilité</th>
                    <th>Actions</th>
                </tr>
                </thead>

                <tbody>

                <% if (articles != null && !articles.isEmpty()) { %>

                <% for (Article article : articles) { %>

                <tr>

                    <td>
                        <div class="product-cell">

                            <% if (article.getImage() != null
                                    && !article.getImage().isBlank()) { %>

                            <img src="<%= contextPath %>/images/<%= escapeHtml(article.getImage()) %>"
                                 alt="<%= escapeHtml(article.getNom()) %>"
                                 class="product-thumbnail">

                            <% } else { %>

                            <div class="product-no-image">PC</div>

                            <% } %>

                            <div>
                                <strong>
                                    <%= escapeHtml(article.getNom()) %>
                                </strong>
                                <small>
                                    #<%= article.getId() %>
                                </small>
                            </div>

                        </div>
                    </td>

                    <td><%= escapeHtml(article.getMarque()) %></td>

                    <td class="product-price">
                        <%= String.format(Locale.FRANCE, "%,.2f",
                                article.getPrix()) %> DH
                    </td>

                    <td><%= article.getStock() %></td>

                    <td>
                        <% if (article.getStock() > 0) { %>
                        <span class="stock-badge available">
                                        Disponible
                                    </span>
                        <% } else { %>
                        <span class="stock-badge unavailable">
                                        Rupture
                                    </span>
                        <% } %>
                    </td>

                    <td>
                        <div class="table-actions">

                            <a href="<%= contextPath %>/articles?id=<%= article.getId() %>"
                               class="btn-edit">
                                Modifier
                            </a>

                            <form method="post"
                                  action="<%= contextPath %>/articles"
                                  onsubmit="return confirm('Voulez-vous vraiment supprimer ce PC ?');">

                                <input type="hidden"
                                       name="action"
                                       value="supprimer">

                                <input type="hidden"
                                       name="id"
                                       value="<%= article.getId() %>">

                                <button type="submit"
                                        class="btn-delete">
                                    Supprimer
                                </button>
                            </form>

                        </div>
                    </td>

                </tr>

                <% } %>

                <% } else { %>

                <tr>
                    <td colspan="6" class="empty-table">
                        Aucun PC trouvé dans le catalogue.
                    </td>
                </tr>

                <% } %>

                </tbody>

            </table>

        </div>

    </section>

    <footer class="articles-footer">
        Gestion des articles — Administration
    </footer>

</div>

<script src="<%= contextPath %>/js/script.js"></script>

</body>
</html>
