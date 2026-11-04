
package com.gestion.controller;

import com.gestion.model.Article;
import com.gestion.service.ArticleService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/catalogue")
public class CatalogueServlet extends HttpServlet {

    private ArticleService service;

    @Override
    public void init() {
        service = new ArticleService();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String recherche = request.getParameter("recherche");

        List<Article> articles;

        if (recherche != null && !recherche.isBlank()) {
            articles = service.rechercher(recherche);
        } else {
            articles = service.listerTous();
        }

        request.setAttribute("articles", articles);
        request.setAttribute("recherche", recherche);

        request.getRequestDispatcher(
                "/WEB-INF/views/client/catalogue.jsp"
        ).forward(request, response);
    }
}
