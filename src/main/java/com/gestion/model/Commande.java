package com.gestion.model;

import jakarta.persistence.*;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "commande")
public class Commande {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private LocalDateTime dateCmd;

    @Enumerated(EnumType.STRING)
    private StatutCommande statut;
    @Column(nullable = false)
    private double total;

    // Le client qui a passé la commande (1 utilisateur - plusieurs commandes)
    @ManyToOne(optional = false)
    @JoinColumn(name = "utilisateur_id")
    private Utilisateur utilisateur;
    @PrePersist
    @PreUpdate
    private void calculerTotalAvantEnregistrement() {
        this.total = 0;

        for (LigneDeCommande ligne : lignes) {
            this.total += ligne.getSousTotal();
        }
    }
    // Composition : les lignes n'existent que dans leur commande
    @OneToMany(mappedBy = "commande", cascade = CascadeType.ALL,
            orphanRemoval = true, fetch = FetchType.EAGER)
    private List<LigneDeCommande> lignes = new ArrayList<>();

    public Commande() {
    }

    public Commande(Utilisateur utilisateur) {
        this.utilisateur = utilisateur;
        this.dateCmd = LocalDateTime.now();
        this.statut = StatutCommande.EN_ATTENTE;
    }

    public Long getId() { return id; }

    public LocalDateTime getDateCmd() { return dateCmd; }
    public void setDateCmd(LocalDateTime dateCmd) { this.dateCmd = dateCmd; }

    public StatutCommande getStatut() { return statut; }
    public void setStatut(StatutCommande statut) { this.statut = statut; }

    public Utilisateur getUtilisateur() { return utilisateur; }
    public void setUtilisateur(Utilisateur utilisateur) { this.utilisateur = utilisateur; }

    public List<LigneDeCommande> getLignes() { return lignes; }

    // Ajoute une ligne et la rattache à cette commande
    public void ajouterLigne(LigneDeCommande ligne) {
        ligne.setCommande(this);
        lignes.add(ligne);
    }

    // Attribut calculé (/total du diagramme de classes) : non stocké en base
    public double getTotal() {
        return total;
    }
}