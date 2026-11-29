package com.gestion.model;

import jakarta.persistence.*;

@Entity
@Table(name = "ligne_commande")
public class LigneDeCommande {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private int quantite;

    // Prix de l'article AU MOMENT de la commande (l'historique ne change pas
    // si l'administrateur modifie le prix plus tard)
    private double prixUnitaire;

    @ManyToOne(optional = false)
    @JoinColumn(name = "commande_id")
    private Commande commande;

    @ManyToOne(optional = false)
    @JoinColumn(name = "article_id")
    private Article article;

    public LigneDeCommande() {
    }

    public LigneDeCommande(Article article, int quantite, double prixUnitaire) {
        this.article = article;
        this.quantite = quantite;
        this.prixUnitaire = prixUnitaire;
    }

    public Long getId() { return id; }

    public int getQuantite() { return quantite; }
    public void setQuantite(int quantite) { this.quantite = quantite; }

    public double getPrixUnitaire() { return prixUnitaire; }
    public void setPrixUnitaire(double prixUnitaire) { this.prixUnitaire = prixUnitaire; }

    public Commande getCommande() { return commande; }
    public void setCommande(Commande commande) { this.commande = commande; }

    public Article getArticle() { return article; }
    public void setArticle(Article article) { this.article = article; }

    // Attribut calculé : non stocké en base
    public double getSousTotal() {
        return prixUnitaire * quantite;
    }
}