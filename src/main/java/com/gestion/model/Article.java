
package com.gestion.model;

import jakarta.persistence.*;

@Entity
@Table(name = "article")
public class Article {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String nom;

    private String marque;

    @Column(length = 2000)
    private String description;

    private double prix;

    private int stock;

    private String image;

    public Article() {
    }

    public Article(String nom, String marque, String description,
                   double prix, int stock, String image) {
        this.nom = nom;
        this.marque = marque;
        this.description = description;
        this.prix = prix;
        this.stock = stock;
        this.image = image;
    }

    public Long getId() {

        return id;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
    }

    public String getMarque() {
        return marque;
    }

    public void setMarque(String marque) {
        this.marque = marque;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public double getPrix() {
        return prix;
    }

    public void setPrix(double prix) {
        this.prix = prix;
    }

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }
}
