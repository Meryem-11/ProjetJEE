package com.gestion.dao;

import com.gestion.config.JPAUtil;
import com.gestion.model.Article;
import com.gestion.model.Commande;
import com.gestion.model.LigneDeCommande;
import com.gestion.model.StatutCommande;
import com.gestion.model.Utilisateur;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import jakarta.persistence.LockModeType;

import java.util.List;
import java.util.Map;
import java.util.TreeMap;

public class CommandeDAO {

    /**
     * Enregistre une commande à partir du panier, en UNE SEULE transaction :
     * vérification du stock, création de la commande et de ses lignes,
     * diminution du stock. Si une étape échoue, rien n'est enregistré.
     */
    public Commande creer(Long idUtilisateur, Map<Long, Integer> panier) {
        EntityManager em = JPAUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();

        try {
            tx.begin();

            Utilisateur utilisateur = em.find(Utilisateur.class, idUtilisateur);

            if (utilisateur == null) {
                throw new IllegalArgumentException("Utilisateur introuvable.");
            }

            Commande commande = new Commande(utilisateur);

            // TreeMap : les articles sont toujours traités dans le même ordre,
            // ce qui évite les blocages entre deux commandes simultanées
            for (Map.Entry<Long, Integer> entree : new TreeMap<>(panier).entrySet()) {

                // Verrou : personne d'autre ne modifie ce stock pendant la transaction
                Article article = em.find(
                        Article.class, entree.getKey(), LockModeType.PESSIMISTIC_WRITE);

                int quantite = entree.getValue();

                if (article == null) {
                    throw new IllegalArgumentException(
                            "Un article de votre panier n'existe plus.");
                }

                if (quantite > article.getStock()) {
                    throw new IllegalArgumentException(
                            "Stock insuffisant pour « " + article.getNom()
                                    + " » (disponible : " + article.getStock() + ").");
                }

                article.setStock(article.getStock() - quantite);

                // Le prix est copié dans la ligne
                commande.ajouterLigne(
                        new LigneDeCommande(article, quantite, article.getPrix()));
            }

            em.persist(commande);   // persiste aussi les lignes (cascade)

            tx.commit();

            return commande;

        } catch (RuntimeException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    /**
     * Annule une commande EN_ATTENTE du client et remet les articles en stock,
     * en une seule transaction.
     */
    public void annuler(Long idCommande, Long idUtilisateur) {
        EntityManager em = JPAUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();

        try {
            tx.begin();

            // Verrou sur la commande : évite deux annulations en même temps
            Commande commande = em.find(
                    Commande.class, idCommande, LockModeType.PESSIMISTIC_WRITE);

            // Un client ne peut annuler que SES commandes
            if (commande == null
                    || !commande.getUtilisateur().getId().equals(idUtilisateur)) {
                throw new IllegalArgumentException("Commande introuvable.");
            }

            if (commande.getStatut() != StatutCommande.EN_ATTENTE) {
                throw new IllegalArgumentException(
                        "Seule une commande en attente peut être annulée.");
            }

            // Remise en stock
            for (LigneDeCommande ligne : commande.getLignes()) {
                Article article = em.find(
                        Article.class, ligne.getArticle().getId(),
                        LockModeType.PESSIMISTIC_WRITE);

                article.setStock(article.getStock() + ligne.getQuantite());
            }

            commande.setStatut(StatutCommande.ANNULEE);

            tx.commit();

        } catch (RuntimeException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    // Commandes d'un client, de la plus récente à la plus ancienne
    public List<Commande> listerParUtilisateur(Long idUtilisateur) {
        EntityManager em = JPAUtil.getEntityManager();

        try {
            return em.createQuery(
                            "SELECT DISTINCT c FROM Commande c "
                                    + "JOIN FETCH c.lignes l "
                                    + "JOIN FETCH l.article "
                                    + "WHERE c.utilisateur.id = :id "
                                    + "ORDER BY c.dateCmd DESC, c.id DESC",
                            Commande.class)
                    .setParameter("id", idUtilisateur)
                    .getResultList();
        } finally {
            em.close();
        }
    }

    // Toutes les commandes, avec leurs clients et leurs articles
    public List<Commande> listerToutes() {
        EntityManager em = JPAUtil.getEntityManager();

        try {
            return em.createQuery(
                    "SELECT DISTINCT c FROM Commande c "
                            + "JOIN FETCH c.utilisateur "
                            + "LEFT JOIN FETCH c.lignes l "
                            + "LEFT JOIN FETCH l.article "
                            + "ORDER BY c.dateCmd DESC, c.id DESC",
                    Commande.class
            ).getResultList();
        } finally {
            em.close();
        }
    }

    // Recherche une commande par son identifiant
    public Commande trouverParId(Long idCommande) {
        EntityManager em = JPAUtil.getEntityManager();

        try {
            List<Commande> resultats = em.createQuery(
                    "SELECT DISTINCT c FROM Commande c "
                            + "JOIN FETCH c.utilisateur "
                            + "LEFT JOIN FETCH c.lignes l "
                            + "LEFT JOIN FETCH l.article "
                            + "WHERE c.id = :id",
                    Commande.class
            ).setParameter("id", idCommande).getResultList();

            return resultats.isEmpty() ? null : resultats.get(0);
        } finally {
            em.close();
        }
    }

    // Modifie le statut d'une commande depuis l'espace ADMIN
    public void modifierStatut(Long idCommande, StatutCommande nouveauStatut) {
        EntityManager em = JPAUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();

        try {
            tx.begin();

            Commande commande = em.find(
                    Commande.class,
                    idCommande,
                    LockModeType.PESSIMISTIC_WRITE
            );

            if (commande == null) {
                throw new IllegalArgumentException("Commande introuvable.");
            }

            StatutCommande ancienStatut = commande.getStatut();

            boolean transitionValide =
                    (ancienStatut == StatutCommande.EN_ATTENTE
                            && (nouveauStatut == StatutCommande.CONFIRMEE
                            || nouveauStatut == StatutCommande.ANNULEE))
                            ||
                            (ancienStatut == StatutCommande.CONFIRMEE
                                    && (nouveauStatut == StatutCommande.EXPEDIEE
                                    || nouveauStatut == StatutCommande.ANNULEE))
                            ||
                            (ancienStatut == StatutCommande.EXPEDIEE
                                    && nouveauStatut == StatutCommande.LIVREE);

            if (!transitionValide) {
                throw new IllegalArgumentException(
                        "Cette modification de statut n'est pas autorisée."
                );
            }

            // Si la commande est annulée, on remet les articles en stock
            if (nouveauStatut == StatutCommande.ANNULEE) {
                remettreStock(em, commande);
            }

            commande.setStatut(nouveauStatut);

            tx.commit();

        } catch (RuntimeException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    // Supprime une commande depuis l'espace ADMIN
    public void supprimer(Long idCommande) {
        EntityManager em = JPAUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();

        try {
            tx.begin();

            Commande commande = em.find(
                    Commande.class,
                    idCommande,
                    LockModeType.PESSIMISTIC_WRITE
            );

            if (commande == null) {
                throw new IllegalArgumentException("Commande introuvable.");
            }

            StatutCommande statut = commande.getStatut();

            if (statut == StatutCommande.EXPEDIEE
                    || statut == StatutCommande.LIVREE) {
                throw new IllegalArgumentException(
                        "Impossible de supprimer une commande expédiée ou livrée."
                );
            }

            // Une commande non annulée a déjà diminué le stock
            if (statut != StatutCommande.ANNULEE) {
                remettreStock(em, commande);
            }

            em.remove(commande);

            tx.commit();

        } catch (RuntimeException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    // Remet en stock les articles d'une commande
    private void remettreStock(EntityManager em, Commande commande) {
        for (LigneDeCommande ligne : commande.getLignes()) {

            Article article = em.find(
                    Article.class,
                    ligne.getArticle().getId(),
                    LockModeType.PESSIMISTIC_WRITE
            );

            if (article == null) {
                throw new IllegalStateException(
                        "Un article de cette commande est introuvable."
                );
            }

            article.setStock(article.getStock() + ligne.getQuantite());
        }
    }

}