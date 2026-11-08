<%@ page contentType="text/html;charset=UTF-8" language="java"
         import="com.gestion.model.Utilisateur" %>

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
    Utilisateur utilisateur = (Utilisateur) session.getAttribute("utilisateur");
%>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Administration - PC Store</title>

    <link rel="stylesheet" href="<%= contextPath %>/css/admin.css">
</head>

<body class="admin">

<header class="admin-header">

    <span class="admin-logo">PC<b>STORE</b></span>

    <div class="admin-right">
        <% if (utilisateur != null) { %>
        <span>Connecté : <%= escapeHtml(utilisateur.getPrenom()) %></span>
        <% } %>
        <a href="<%= contextPath %>/logout" class="admin-logout">Déconnexion</a>
    </div>

</header>

<main class="admin-main">

    <span class="admin-tag">ESPACE ADMINISTRATION</span>
    <h1>Tableau de bord</h1>
    <p class="admin-intro">Choisissez ce que vous souhaitez gérer.</p>

    <section class="admin-grid">

        <a href="<%= contextPath %>/utilisateurs" class="admin-card">
            <div class="admin-icon">👥</div>
            <h2>Utilisateurs</h2>
            <p>Ajouter, modifier ou supprimer les comptes clients et administrateurs.</p>
            <span class="admin-link">Gérer les utilisateurs &rarr;</span>
        </a>

        <a href="<%= contextPath %>/articles" class="admin-card">
            <div class="admin-icon">💻</div>
            <h2>Articles</h2>
            <p>Gérer le catalogue : produits, prix, stock et photos.</p>
            <span class="admin-link">Gérer les articles &rarr;</span>
        </a>

        <div class="admin-card disabled">
            <span class="admin-soon">Bientôt</span>
            <div class="admin-icon">🧾</div>
            <h2>Commandes</h2>
            <p>Consulter les commandes des clients et suivre leur statut.</p>
            <span class="admin-link">Gérer les commandes &rarr;</span>
        </div>

    </section>

</main>

<footer class="admin-footer">
    <p>© 2026 PC Store - Administration</p>
</footer>

</body>
</html>