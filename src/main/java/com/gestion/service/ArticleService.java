
package com.gestion.service;

import com.gestion.dao.ArticleDAO;
import com.gestion.model.Article;

import java.util.List;

public class ArticleService {

    private final ArticleDAO dao = new ArticleDAO();

    // Ajouter un article
    public void ajouter(Article article) {

        verifierArticle(article);

        dao.ajouter(article);
    }

    // Lister les articles
    public List<Article> listerTous() {
        return dao.listerTous();
    }

    // Trouver un article
    public Article trouverParId(Long id) {
        return dao.trouverParId(id);
    }

    // Modifier un article
    public void modifier(Article article) {

        verifierArticle(article);

        if (article.getId() == null ||
                dao.trouverParId(article.getId()) == null) {
            throw new IllegalArgumentException(
                    "Article introuvable."
            );
        }

        dao.modifier(article);
    }

    // Supprimer un article
    public void supprimer(Long id) {

        if (id == null || dao.trouverParId(id) == null) {
            throw new IllegalArgumentException(
                    "Article introuvable."
            );
        }

        dao.supprimer(id);
    }

    // Rechercher des articles
    public List<Article> rechercher(String motCle) {

        if (motCle == null || motCle.isBlank()) {
            return dao.listerTous();
        }

        return dao.rechercher(motCle.trim());// trim pour supprimmer les espaces
    }

    // Verifier les informations de l'article
    private void verifierArticle(Article article) {

        if (article == null) {
            throw new IllegalArgumentException(
                    "Article invalide."
            );
        }

        if (article.getNom() == null ||
                article.getNom().isBlank()) {
            throw new IllegalArgumentException(
                    "Le nom est obligatoire."
            );
        }

        if (article.getMarque() == null ||
                article.getMarque().isBlank()) {
            throw new IllegalArgumentException(
                    "La marque est obligatoire."
            );
        }

        if (article.getPrix() <= 0) {
            throw new IllegalArgumentException(
                    "Le prix doit être supérieur à zéro."
            );
        }

        if (article.getStock() < 0) {
            throw new IllegalArgumentException(
                    "Le stock ne peut pas être négatif."
            );
        }
    }
}
