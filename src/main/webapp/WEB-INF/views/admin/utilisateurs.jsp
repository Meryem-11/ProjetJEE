
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.gestion.model.Utilisateur" %>
<%@ page import="com.gestion.model.Role" %>

<%
    List<Utilisateur> utilisateurs =
            (List<Utilisateur>) request.getAttribute("utilisateurs");

    Utilisateur utilisateurEdite =
            (Utilisateur) request.getAttribute("utilisateurEdite");

    String erreur = (String) request.getAttribute("erreur");

    Role[] roles = (Role[]) request.getAttribute("roles");
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Gestion des utilisateurs</title>
    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/style.css">
</head>

<body>

<div class="container">
<a href="<%= request.getContextPath() %>/admin"
   style="display:inline-block;margin-bottom:10px;font-size:14px;font-weight:600;color:#52647a;text-decoration:none;">
    &larr; Tableau de bord
</a>
    <h1>Gestion des utilisateurs</h1>

    <% if (erreur != null) { %>
    <p class="erreur"><%= erreur %></p>
    <% } %>

    <% if (utilisateurEdite != null) { %>

    <section class="form-section">
        <h2>Modifier un utilisateur</h2>

        <form method="post"
              action="<%= request.getContextPath() %>/utilisateurs">

            <input type="hidden" name="action" value="modifier">
            <input type="hidden" name="id"
                   value="<%= utilisateurEdite.getId() %>">

            <label>Nom</label>
            <input type="text" name="nom"
                   value="<%= utilisateurEdite.getNom() %>" required>

            <label>Prénom</label>
            <input type="text" name="prenom"
                   value="<%= utilisateurEdite.getPrenom() %>" required>

            <label>Email</label>
            <input type="email" name="email"
                   value="<%= utilisateurEdite.getEmail() %>" required>

            <label>Nouveau mot de passe (facultatif)</label>
            <input type="password" name="mdp">

            <label>Rôle</label>
            <select name="role">
                <% if (roles != null) {
                    for (Role role : roles) { %>
                <option value="<%= role.name() %>"
                        <%= utilisateurEdite.getRole() == role
                                ? "selected" : "" %>>
                    <%= role.name() %>
                </option>
                <%  }
                } %>
            </select>

            <button type="submit">Enregistrer</button>

            <a class="btn-cancel"
               href="<%= request.getContextPath() %>/utilisateurs">
                Annuler
            </a>

        </form>
    </section>

    <% } else { %>

    <section class="form-section">
        <h2>Ajouter un utilisateur</h2>

        <form method="post"
              action="<%= request.getContextPath() %>/utilisateurs">

            <input type="hidden" name="action" value="ajouter">

            <label>Nom</label>
            <input type="text" name="nom" required>

            <label>Prénom</label>
            <input type="text" name="prenom" required>

            <label>Email</label>
            <input type="email" name="email" required>

            <label>Mot de passe</label>
            <input type="password" name="mdp" required>

            <label>Rôle</label>
            <select name="role">
                <% if (roles != null) {
                    for (Role role : roles) { %>
                <option value="<%= role.name() %>">
                    <%= role.name() %>
                </option>
                <%  }
                } %>
            </select>

            <button type="submit">Ajouter</button>

        </form>
    </section>

    <% } %>

    <section class="table-section">

        <h2>Liste des utilisateurs</h2>

        <table>
            <thead>
            <tr>
                <th>ID</th>
                <th>Nom</th>
                <th>Prénom</th>
                <th>Email</th>
                <th>Rôle</th>
                <th>Actions</th>
            </tr>
            </thead>

            <tbody>

            <% if (utilisateurs != null && !utilisateurs.isEmpty()) {
                for (Utilisateur u : utilisateurs) { %>

            <tr>
                <td><%= u.getId() %></td>
                <td><%= u.getNom() %></td>
                <td><%= u.getPrenom() %></td>
                <td><%= u.getEmail() %></td>
                <td><%= u.getRole() %></td>

                <td class="actions">

                    <a href="<%= request.getContextPath() %>/utilisateurs?id=<%= u.getId() %>">
                        Modifier
                    </a>

                    <form method="post"
                          action="<%= request.getContextPath() %>/utilisateurs"
                          onsubmit="return confirmerSuppression();">

                        <input type="hidden" name="action"
                               value="supprimer">

                        <input type="hidden" name="id"
                               value="<%= u.getId() %>">

                        <button type="submit" class="btn-delete">
                            Supprimer
                        </button>

                    </form>

                </td>
            </tr>

            <%  }
            } else { %>

            <tr>
                <td colspan="6">Aucun utilisateur pour le moment.</td>
            </tr>

            <% } %>

            </tbody>
        </table>

    </section>

</div>

<script src="<%= request.getContextPath() %>/js/script.js"></script>

</body>
</html>