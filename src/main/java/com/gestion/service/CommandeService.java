
package com.gestion.service;

import com.gestion.dao.CommandeDAO;
import com.gestion.model.Commande;
import com.gestion.model.StatutCommande;

import java.util.List;
import java.util.Map;

public class CommandeService {

    private final CommandeDAO dao = new CommandeDAO();

    // Transforme le panier en commande
    public Commande passerCommande(Long idUtilisateur, Map<Long, Integer> panier) {

        if (panier == null || panier.isEmpty()) {
            throw new IllegalArgumentException("Votre panier est vide.");
        }

        for (int quantite : panier.values()) {
            if (quantite <= 0) {
                throw new IllegalArgumentException("Quantite invalide dans le panier.");
            }
        }

        return dao.creer(idUtilisateur, panier);
    }

    // Annuler une commande en attente du client
    public void annuler(Long idCommande, Long idUtilisateur) {
        dao.annuler(idCommande, idUtilisateur);
    }

    // Les commandes d'un client
    public List<Commande> listerMesCommandes(Long idUtilisateur) {
        return dao.listerParUtilisateur(idUtilisateur);
    }

    // Toutes les commandes des clients (ADMIN)
    public List<Commande> listerToutesLesCommandes() {
        return dao.listerToutes();
    }

    // Consulter les details d'une commande (ADMIN)
    public Commande trouverCommande(Long idCommande) {
        if (idCommande == null || idCommande <= 0) {
            throw new IllegalArgumentException("Identifiant de commande invalide.");
        }

        Commande commande = dao.trouverParId(idCommande);

        if (commande == null) {
            throw new IllegalArgumentException("Commande introuvable.");
        }

        return commande;
    }

    // Modifier le statut d'une commande (ADMIN)
    public void modifierStatut(Long idCommande, StatutCommande nouveauStatut) {
        if (idCommande == null || idCommande <= 0 || nouveauStatut == null) {
            throw new IllegalArgumentException("Informations de commande invalides.");
        }

        dao.modifierStatut(idCommande, nouveauStatut);
    }

    // Supprimer une commande (ADMIN)
    public void supprimerCommande(Long idCommande) {
        if (idCommande == null || idCommande <= 0) {
            throw new IllegalArgumentException("Identifiant de commande invalide.");
        }

        dao.supprimer(idCommande);
    }
}
