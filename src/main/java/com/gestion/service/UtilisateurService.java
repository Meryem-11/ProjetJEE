package com.gestion.service;

import com.gestion.dao.UtilisateurDAO;
import com.gestion.model.Role;
import com.gestion.model.Utilisateur;

import java.util.List;

public class UtilisateurService {

    private UtilisateurDAO dao = new UtilisateurDAO();

    public void ajouter(String nom, String prenom, String email, String mdp, Role role) {
        if (nom.isBlank() || prenom.isBlank() || email.isBlank() || mdp.isBlank()) {
            throw new IllegalArgumentException("Tous les champs sont obligatoires.");
        }
        if (dao.trouverParEmail(email) != null) {
            throw new IllegalArgumentException("Cet email existe déjà.");
        }
        dao.ajouter(new Utilisateur(nom, prenom, email, mdp, role));
    }

    public void modifier(Long id, String nom, String prenom, String email, String mdp, Role role) {
        Utilisateur u = dao.trouverParId(id);
        if (u == null) {
            throw new IllegalArgumentException("Utilisateur introuvable.");
        }
        u.setNom(nom);
        u.setPrenom(prenom);
        u.setEmail(email);
        u.setRole(role);
        if (!mdp.isBlank()) {          // mot de passe laissé vide = inchangé
            u.setMdp(mdp);
        }
        dao.modifier(u);
    }

    public void supprimer(Long id) {
        dao.supprimer(id);
    }

    public Utilisateur trouverParId(Long id) {
        return dao.trouverParId(id);
    }

    public List<Utilisateur> listerTous() {
        return dao.listerTous();
    }

    // Retourne l'utilisateur si email + mot de passe corrects, sinon null
    public Utilisateur authentifier(String email, String mdp) {
        Utilisateur u = dao.trouverParEmail(email);
        if (u != null && u.getMdp().equals(mdp)) {
            return u;
        }
        return null;
    }
}