package com.gestion.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Sert les images des articles.
 * Les photos uploadées sont dans ~/GestionCommandesUploads/articles,
 * un dossier hors du projet : il faut donc une servlet pour les afficher.
 * Si le fichier n'existe pas là-bas, on cherche dans webapp/images (ex : lenovo.png).
 */
@WebServlet("/images/*")
public class ImageServlet extends HttpServlet {

    private final Path uploadDir = Paths.get(
            System.getProperty("user.home"),
            "GestionCommandesUploads",
            "articles"
    ).toAbsolutePath().normalize();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String info = request.getPathInfo();   // ex : "/abc123.png"

        if (info == null || info.length() < 2) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String nom = info.substring(1);

        // Sécurité : pas de sous-dossier ni de ".."
        if (nom.contains("/") || nom.contains("\\") || nom.contains("..")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String mime = getServletContext().getMimeType(nom);
        response.setContentType(mime != null ? mime : "application/octet-stream");
        response.setHeader("Cache-Control", "public, max-age=86400");

        // 1) Dossier des uploads
        Path fichier = uploadDir.resolve(nom).normalize();

        if (fichier.startsWith(uploadDir) && Files.isRegularFile(fichier)) {
            response.setContentLengthLong(Files.size(fichier));
            try (OutputStream out = response.getOutputStream()) {
                Files.copy(fichier, out);
            }
            return;
        }

        // 2) Dossier webapp/images (images fournies avec le projet)
        try (InputStream in = getServletContext().getResourceAsStream("/images/" + nom)) {

            if (in == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            try (OutputStream out = response.getOutputStream()) {
                in.transferTo(out);
            }
        }
    }
}