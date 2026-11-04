package com.gestion.dao;

import com.gestion.config.JPAUtil;
import com.gestion.model.Utilisateur;
import jakarta.persistence.EntityManager;

import java.util.List;

public class UtilisateurDAO {

    public void ajouter(Utilisateur u) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(u);
            em.getTransaction().commit();
        } finally {
            em.close();
        }
    }

    public void modifier(Utilisateur u) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.merge(u);
            em.getTransaction().commit();
        } finally {
            em.close();
        }
    }

    public void supprimer(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            Utilisateur u = em.find(Utilisateur.class, id);
            if (u != null) {
                em.remove(u);
            }
            em.getTransaction().commit();
        } finally {
            em.close();
        }
    }

    // Retourne null si l'utilisateur n'existe pas
    public Utilisateur trouverParId(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.find(Utilisateur.class, id);
        } finally {
            em.close();
        }
    }

    // Retourne null si aucun utilisateur n'a cet email
    public Utilisateur trouverParEmail(String email) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            List<Utilisateur> liste = em
                    .createQuery("SELECT u FROM Utilisateur u WHERE u.email = :email", Utilisateur.class)
                    .setParameter("email", email)
                    .getResultList();
            return liste.isEmpty() ? null : liste.get(0);
        } finally {
            em.close();
        }
    }

    public List<Utilisateur> listerTous() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery("SELECT u FROM Utilisateur u", Utilisateur.class).getResultList();
        } finally {
            em.close();
        }
    }
}