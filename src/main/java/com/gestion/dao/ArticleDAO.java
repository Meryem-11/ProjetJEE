
package com.gestion.dao;

import com.gestion.config.JPAUtil;
import com.gestion.model.Article;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;

import java.util.List;

public class ArticleDAO {

    // Ajouter un article
    public void ajouter(Article article) {
        EntityManager em = JPAUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();
        //Au lieu d'écrire chaque fois :
        //em.getTransaction().begin();
        //em.getTransaction().commit();
        //Nous pouvons utiliser directement tx
        try {

            tx.begin();
            em.persist(article);
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    // Lister tous les articles
    public List<Article> listerTous() {
        EntityManager em = JPAUtil.getEntityManager();

        try {
            return em.createQuery(
                    "SELECT a FROM Article a ORDER BY a.id DESC",
                    Article.class
            ).getResultList();
        } finally {
            em.close();
        }
    }

    // Rechercher un article par son identifiant
    public Article trouverParId(Long id) {
        EntityManager em = JPAUtil.getEntityManager();

        try {
            return em.find(Article.class, id);
        } finally {
            em.close();
        }
    }

    // Modifier un article
    public void modifier(Article article) {
        EntityManager em = JPAUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();

        try {
            tx.begin();
            em.merge(article);
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    // Supprimer un article
    public void supprimer(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();

        try {
            tx.begin();

            Article article = em.find(Article.class, id);

            if (article != null) {
                em.remove(article);
            }

            tx.commit();
        } catch (Exception e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    // Rechercher par nom ou marque
    public List<Article> rechercher(String motCle) {
        EntityManager em = JPAUtil.getEntityManager();

        try {
            return em.createQuery(
                            "SELECT a FROM Article a " +
                                    "WHERE LOWER(a.nom) LIKE :mot " +
                                    "OR LOWER(a.marque) LIKE :mot " +
                                    "ORDER BY a.id DESC",
                            Article.class
                    )
                    .setParameter("mot", "%" + motCle.toLowerCase() + "%")
                    .getResultList();
        } finally {
            em.close();
        }
    }
}
