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
}