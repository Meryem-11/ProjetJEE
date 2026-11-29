<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Créer un compte</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/style.css">
</head>

<body class="login-page">

<div class="container">

    <h1>Créer un compte</h1>

    <% if (request.getAttribute("erreur") != null) { %>
    <p class="erreur">
        <%= request.getAttribute("erreur") %>
    </p>
    <% } %>

    <form method="post"
          action="<%= request.getContextPath() %>/inscription">

        <label>Nom</label>
        <input type="text" name="nom" required
               value="<%= request.getAttribute("nom") != null ? request.getAttribute("nom") : "" %>">

        <label>Prénom</label>
        <input type="text" name="prenom" required
               value="<%= request.getAttribute("prenom") != null ? request.getAttribute("prenom") : "" %>">

        <label>Email</label>
        <input type="email" name="email" required
               value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>">

        <label>Mot de passe</label>
        <input type="password" name="mdp" required>

        <label>Confirmer le mot de passe</label>
        <input type="password" name="confirmation" required>

        <button type="submit">Créer mon compte</button>

    </form>

    <p class="lien-inscription">
        Déjà un compte ?
        <a href="<%= request.getContextPath() %>/login">Se connecter</a>
    </p>
<p class="lien-inscription">
    <a href="<%= request.getContextPath() %>/catalogue">&larr; Retour au catalogue</a>
</p>
</div>

</body>
</html>