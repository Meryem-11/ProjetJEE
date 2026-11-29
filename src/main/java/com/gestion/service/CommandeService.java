package com.gestion.service;

import com.gestion.dao.CommandeDAO;
import com.gestion.model.Commande;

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
                throw new IllegalArgumentException("Quantité invalide dans le panier.");
            }
        }

        return dao.creer(idUtilisateur, panier);
    }

    // Annuler une commande en attente (et remettre le stock)
    public void annuler(Long idCommande, Long idUtilisateur) {
        dao.annuler(idCommande, idUtilisateur);
    }

    // Les commandes d'un client
    public List<Commande> listerMesCommandes(Long idUtilisateur) {
        return dao.listerParUtilisateur(idUtilisateur);
    }
}