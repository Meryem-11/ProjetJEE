package com.gestion.model;

public enum StatutCommande {

    EN_ATTENTE("En attente"),
    VALIDEE("Validée"),
    LIVREE("Livrée"),
    ANNULEE("Annulée");

    private final String libelle;

    StatutCommande(String libelle) {
        this.libelle = libelle;
    }

    // Texte affiché dans les pages
    public String getLibelle() {
        return libelle;
    }
}