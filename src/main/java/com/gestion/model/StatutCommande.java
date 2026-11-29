
package com.gestion.model;

public enum StatutCommande {

    EN_ATTENTE("En attente"),
    CONFIRMEE("Confirmée"),
    EXPEDIEE("Expédiée"),
    LIVREE("Livrée"),
    ANNULEE("Annulée");

    private final String libelle;

    StatutCommande(String libelle) {
        this.libelle = libelle;
    }

    // Texte affiche dans les pages
    public String getLibelle() {
        return libelle;
    }
}
