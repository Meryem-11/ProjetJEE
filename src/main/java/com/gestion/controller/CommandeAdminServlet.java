
package com.gestion.controller;

import com.gestion.model.Commande;
import com.gestion.model.StatutCommande;
import com.gestion.service.CommandeService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/admin/commandes")
public class CommandeAdminServlet extends HttpServlet {

    private final CommandeService service = new CommandeService();

    // Affiche la liste des commandes ou le detail d'une commande
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");

        try {

            // Afficher toutes les commandes
            if (idParam == null || idParam.isBlank()) {

                request.setAttribute(
                        "commandes",
                        service.listerToutesLesCommandes()
                );

                request.getRequestDispatcher(
                        "/WEB-INF/views/admin/commandes.jsp"
                ).forward(request, response);

            } else {

                // Afficher le detail d'une commande
                Long id = Long.parseLong(idParam);

                Commande commande = service.trouverCommande(id);

                request.setAttribute("commandeDetail", commande);

                request.getRequestDispatcher(
                        "/WEB-INF/views/admin/commande-detail.jsp"
                ).forward(request, response);
            }

        } catch (NumberFormatException e) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Identifiant de commande invalide."
            );

        } catch (IllegalArgumentException e) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    e.getMessage()
            );
        }
    }

    // Traite les actions de l'administrateur
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        String idParam = request.getParameter("id");
        String retour = request.getParameter("retour");

        HttpSession session = request.getSession();

        try {

            // Verifier l'identifiant de la commande
            if (idParam == null || idParam.isBlank()) {
                throw new IllegalArgumentException(
                        "Identifiant de commande manquant."
                );
            }

            Long id = Long.parseLong(idParam);

            if ("statut".equals(action)) {

                // Modifier le statut de la commande
                String statutParam = request.getParameter("statut");

                if (statutParam == null || statutParam.isBlank()) {
                    throw new IllegalArgumentException(
                            "Veuillez choisir un statut."
                    );
                }

                StatutCommande nouveauStatut =
                        StatutCommande.valueOf(statutParam);

                service.modifierStatut(id, nouveauStatut);

                session.setAttribute(
                        "flash",
                        "Le statut de la commande a ete modifie."
                );

            } else if ("supprimer".equals(action)) {

                // Supprimer la commande
                service.supprimerCommande(id);

                session.setAttribute(
                        "flash",
                        "La commande a ete supprimee."
                );

            } else {

                throw new IllegalArgumentException(
                        "Action non reconnue."
                );
            }

        } catch (IllegalArgumentException e) {

            // Afficher les erreurs de validation
            session.setAttribute("flash", e.getMessage());

        } catch (Exception e) {

            // Enregistrer les erreurs inattendues
            log("Erreur lors du traitement d'une commande", e);

            session.setAttribute(
                    "flash",
                    "Une erreur est survenue lors du traitement de la commande."
            );
        }

        // Choisir la page de retour
        if ("detail".equals(retour)
                && idParam != null
                && idParam.matches("\\d+")) {

            response.sendRedirect(
                    request.getContextPath()
                            + "/admin/commandes?id="
                            + idParam
            );

        } else {

            response.sendRedirect(
                    request.getContextPath() + "/admin/commandes"
            );
        }
    }
}
