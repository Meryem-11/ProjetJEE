<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Connexion</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/style.css">
</head>

<body class="login-page">

<div class="container">

    <h1>Connexion</h1>

    <% if (request.getAttribute("erreur") != null) { %>
    <p class="erreur">
        <%= request.getAttribute("erreur") %>
    </p>
    <% } %>

    <form method="post"
          action="login">

        <label>Email</label>
        <input type="email" name="email" required>

        <label>Mot de passe</label>
        <input type="password" name="mdp" required>

        <button type="submit">Se connecter</button>

    </form>
<p class="lien-inscription">
    Pas encore de compte ?
    <a href="<%= request.getContextPath() %>/inscription">Créer un compte</a>
</p>
<p class="lien-inscription">
    <a href="<%= request.getContextPath() %>/catalogue">&larr; Retour au catalogue</a>
</p>
</div>

</body>
</html>