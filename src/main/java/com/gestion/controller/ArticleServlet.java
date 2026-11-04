
package com.gestion.controller;

import com.gestion.model.Article;
import com.gestion.service.ArticleService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

@WebServlet("/articles")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 6 * 1024 * 1024
)
public class ArticleServlet extends HttpServlet {

    private final ArticleService service = new ArticleService();

    // Dossier permanent de stockage des photos
    private final Path uploadDir = Paths.get(
            System.getProperty("user.home"),
            "GestionCommandesUploads",
            "articles"
    );

    @Override
    public void init() throws ServletException {
        try {
            Files.createDirectories(uploadDir);
        } catch (IOException e) {
            throw new ServletException(
                    "Impossible de creer le dossier des images.", e
            );
        }
    }

    // Afficher la liste des articles
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String id = request.getParameter("id");
        String recherche = request.getParameter("recherche");

        if (id != null && !id.isBlank()) {
            try {
                Article article = service.trouverParId(Long.valueOf(id));

                if (article == null) {
                    request.setAttribute("erreur", "Article introuvable.");
                } else {
                    request.setAttribute("articleEdite", article);
                }

            } catch (NumberFormatException e) {
                request.setAttribute("erreur", "Identifiant invalide.");
            }
        }

        if (recherche != null && !recherche.isBlank()) {
            request.setAttribute("articles", service.rechercher(recherche));
            request.setAttribute("recherche", recherche);
        } else {
            request.setAttribute("articles", service.listerTous());
        }

        request.getRequestDispatcher(
                "/WEB-INF/views/admin/articles.jsp"
        ).forward(request, response);
    }

    // Ajouter, modifier ou supprimer un article
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        try {
            if ("ajouter".equals(action)) {
                ajouterArticle(request);

            } else if ("modifier".equals(action)) {
                modifierArticle(request);

            } else if ("supprimer".equals(action)) {
                supprimerArticle(request);

            } else {
                throw new IllegalArgumentException(
                        "Action inconnue."
                );
            }

            response.sendRedirect(
                    request.getContextPath() + "/articles"
            );

        } catch (IllegalArgumentException e) {
            request.setAttribute("erreur", e.getMessage());
            afficherListe(request, response);

        } catch (Exception e) {
            log("Erreur lors du traitement d'un article.", e);
            request.setAttribute(
                    "erreur",
                    "Une erreur est survenue lors de l'operation."
            );
            afficherListe(request, response);
        }
    }

    // Ajouter un article
    private void ajouterArticle(HttpServletRequest request)
            throws Exception {

        String nom = request.getParameter("nom");
        String marque = request.getParameter("marque");
        String description = request.getParameter("description");

        double prix = Double.parseDouble(
                request.getParameter("prix")
        );

        int stock = Integer.parseInt(
                request.getParameter("stock")
        );

        Part imagePart = request.getPart("image");
        String nomImage = enregistrerImage(imagePart);

        Article article = new Article(
                nom, marque, description, prix, stock, nomImage
        );

        service.ajouter(article);
    }

    // Modifier un article
    private void modifierArticle(HttpServletRequest request)
            throws Exception {

        Long id = Long.valueOf(request.getParameter("id"));

        Article article = service.trouverParId(id);

        if (article == null) {
            throw new IllegalArgumentException(
                    "Article introuvable."
            );
        }

        article.setNom(request.getParameter("nom"));
        article.setMarque(request.getParameter("marque"));
        article.setDescription(request.getParameter("description"));

        article.setPrix(Double.parseDouble(
                request.getParameter("prix")
        ));

        article.setStock(Integer.parseInt(
                request.getParameter("stock")
        ));

        String ancienneImage = article.getImage();

        Part imagePart = request.getPart("image");

        // Si une nouvelle photo est envoyee, on remplace l'ancienne
        if (imagePart != null && imagePart.getSize() > 0) {
            String nouvelleImage = enregistrerImage(imagePart);
            article.setImage(nouvelleImage);
        }

        service.modifier(article);

        // Supprimer l'ancienne photo apres la modification
        if (imagePart != null && imagePart.getSize() > 0
                && ancienneImage != null) {
            supprimerFichier(ancienneImage);
        }
    }

    // Supprimer un article
    private void supprimerArticle(HttpServletRequest request)
            throws Exception {

        Long id = Long.valueOf(request.getParameter("id"));

        Article article = service.trouverParId(id);

        if (article == null) {
            throw new IllegalArgumentException(
                    "Article introuvable."
            );
        }

        String nomImage = article.getImage();

        service.supprimer(id);

        if (nomImage != null) {
            supprimerFichier(nomImage);
        }
    }

    // Enregistrer une image sur le serveur
    private String enregistrerImage(Part part)
            throws IOException {

        if (part == null || part.getSize() == 0) {
            return null;
        }

        String type = part.getContentType();

        if (type == null || !type.toLowerCase().startsWith("image/")) {
            throw new IllegalArgumentException(
                    "Le fichier doit etre une image."
            );
        }

        String nomOriginal = Paths.get(
                part.getSubmittedFileName()
        ).getFileName().toString();

        String extension = "";

        int position = nomOriginal.lastIndexOf('.');

        if (position >= 0) {
            extension = nomOriginal.substring(position).toLowerCase();
        }

        if (!extension.matches("\\.(jpg|jpeg|png|webp)")) {
            throw new IllegalArgumentException(
                    "Formats acceptes : JPG, JPEG, PNG et WEBP."
            );
        }

        String nouveauNom = UUID.randomUUID() + extension;

        Path destination = uploadDir.resolve(nouveauNom);

        try (InputStream input = part.getInputStream()) {
            Files.copy(
                    input,
                    destination,
                    StandardCopyOption.REPLACE_EXISTING
            );
        }

        return nouveauNom;
    }

    // Supprimer un fichier image
    private void supprimerFichier(String nomImage) throws IOException {
        if (nomImage == null || nomImage.isBlank()) {
            return;
        }

        Path fichier = uploadDir.resolve(nomImage).normalize();

        if (fichier.getParent().equals(uploadDir.normalize())) {
            Files.deleteIfExists(fichier);
        }
    }

    // Recharger la liste apres une erreur
    private void afficherListe(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("articles", service.listerTous());

        request.getRequestDispatcher(
                "/WEB-INF/views/admin/articles.jsp"
        ).forward(request, response);
    }
}
