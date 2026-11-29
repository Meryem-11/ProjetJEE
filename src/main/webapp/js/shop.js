// shop.js : catalogue (recherche, filtres, tri, ajout au panier) + messages

(function () {
    "use strict";

    const toast = document.getElementById("toast");
    const badge = document.getElementById("cartBadge");
    const cartLink = document.getElementById("cartLink");
    const header = document.querySelector(".shop-header");

    let toastTimer;

    // ---------- Outils ----------
    // minuscules + sans accents, pour que "ecran" trouve "écran"
    function normaliser(texte) {
        return (texte || "")
            .toString()
            .toLowerCase()
            .normalize("NFD")
            .replace(/[\u0300-\u036f]/g, "")
            .trim();
    }

    // "5 990,00 DH" -> 5990
    function lirePrix(carte) {
        const el = carte.querySelector(".card-price strong");
        const brut = el ? el.textContent.replace(/[^0-9,]/g, "").replace(",", ".") : "";
        const prix = parseFloat(brut);
        return isNaN(prix) ? 0 : prix;
    }

    // ---------- Message flottant ----------
    function showToast(message, ok) {
        if (!toast || !message) {
            return;
        }

        toast.textContent = message;
        toast.className = "toast show " + (ok ? "toast-ok" : "toast-error");

        clearTimeout(toastTimer);
        toastTimer = setTimeout(function () {
            toast.classList.remove("show");
        }, 3200);
    }

    // ---------- Compteur du panier ----------
    function setBadge(count) {
        if (!badge) {
            return;
        }

        badge.textContent = count;
        badge.classList.toggle("is-empty", count <= 0);

        badge.classList.remove("bump");
        void badge.offsetWidth;            // relance l'animation
        badge.classList.add("bump");
    }

    // ---------- L'image du produit vole vers le panier ----------
    function flyToCart(carte) {
        if (!carte || !cartLink) {
            return;
        }

        const img = carte.querySelector(".card-media img");

        if (!img) {
            return;
        }

        const depart = img.getBoundingClientRect();
        const arrivee = cartLink.getBoundingClientRect();

        const clone = img.cloneNode();
        clone.className = "fly-img";
        clone.style.left = depart.left + "px";
        clone.style.top = depart.top + "px";
        clone.style.width = depart.width + "px";
        clone.style.height = depart.height + "px";

        document.body.appendChild(clone);

        const dx = (arrivee.left + arrivee.width / 2) - (depart.left + depart.width / 2);
        const dy = (arrivee.top + arrivee.height / 2) - (depart.top + depart.height / 2);

        requestAnimationFrame(function () {
            clone.style.transform = "translate(" + dx + "px, " + dy + "px) scale(0.08)";
            clone.style.opacity = "0.3";
        });

        setTimeout(function () {
            clone.remove();
        }, 850);
    }
    // ---------- Fenêtre « connexion requise » (visiteur non connecté) ----------
    let modal = null;

    function estConnecte() {
        return document.body.dataset.connecte !== "false";
    }

    function fermerModal() {
        if (modal) {
            modal.classList.remove("show");
        }
    }

    function ouvrirModalConnexion() {
        if (!modal) {
            modal = document.createElement("div");
            modal.className = "modal";
            modal.setAttribute("role", "dialog");
            modal.setAttribute("aria-modal", "true");
            modal.setAttribute("aria-labelledby", "modalTitre");
            modal.innerHTML =
                '<div class="modal-box">' +
                '<button type="button" class="modal-close" aria-label="Fermer">&times;</button>' +
                '<div class="modal-icon">&#128274;</div>' +
                '<h3 id="modalTitre">Connexion requise</h3>' +
                '<p>Pour ajouter un article au panier ou passer une commande, ' +
                'connectez-vous ou créez un compte.</p>' +
                '<div class="modal-actions">' +
                '<a class="modal-btn primary" href="' + document.body.dataset.login + '">Se connecter</a>' +
                '<a class="modal-btn" href="' + document.body.dataset.inscription + '">Créer un compte</a>' +
                '</div></div>';

            modal.addEventListener("click", function (event) {
                if (event.target === modal || event.target.classList.contains("modal-close")) {
                    fermerModal();
                }
            });

            document.addEventListener("keydown", function (event) {
                if (event.key === "Escape") {
                    fermerModal();
                }
            });

            document.body.appendChild(modal);
        }

        modal.classList.add("show");
        modal.querySelector(".primary").focus();
    }
    // ---------- Ajout au panier sans recharger la page ----------
    async function ajouterAuPanier(form) {
        const bouton = form.querySelector("button");
        const carte = form.closest(".card");
        // Visiteur non connecté : proposer de se connecter ou de créer un compte
        if (!estConnecte()) {
            ouvrirModalConnexion();
            return;
        }
        if (bouton.disabled) {
            return;
        }

        const texteInitial = bouton.innerHTML;
        let reussi = false;

        bouton.disabled = true;
        bouton.textContent = "Ajout...";

        try {
            const res = await fetch(form.getAttribute("action"), {
                method: "POST",
                credentials: "same-origin",
                headers: {
                    "X-Requested-With": "fetch",
                    "Content-Type": "application/x-www-form-urlencoded"
                },
                body: new URLSearchParams(new FormData(form)).toString()
            });

            // Session expirée : le serveur renvoie la page de connexion
            const type = res.headers.get("content-type") || "";
            if (res.redirected || type.indexOf("application/json") === -1) {
                window.location.href = document.body.dataset.login;
                return;
            }

            const data = await res.json();

            // Pas connecté : on envoie vers la page de login
                       if (res.status === 401) {
                           ouvrirModalConnexion();
                           return;
                       }

            showToast(data.message, data.ok);

            if (data.ok) {
                reussi = true;
                setBadge(data.count);

                // L'animation est décorative : une erreur ici ne doit rien casser
                try {
                    flyToCart(carte);
                } catch (e) {
                    // ignoré
                }
            }

        } catch (erreur) {
            showToast("Une erreur est survenue. Réessayez.", false);

        } finally {
            if (reussi) {
                // Confirmation visuelle sur le bouton pendant un instant
                bouton.textContent = "\u2713 Ajouté";
                bouton.classList.add("done");

                setTimeout(function () {
                    bouton.innerHTML = texteInitial;
                    bouton.classList.remove("done");
                    bouton.disabled = false;
                }, 1400);
            } else {
                bouton.innerHTML = texteInitial;
                bouton.disabled = false;
            }
        }
    }

    document.querySelectorAll(".js-add-form").forEach(function (form) {
        form.addEventListener("submit", function (event) {
            event.preventDefault();
            ajouterAuPanier(form);
        });
    });
    // Visiteur : le lien Panier ouvre aussi la fenêtre de connexion
    if (cartLink && !estConnecte()) {
        cartLink.addEventListener("click", function (event) {
            event.preventDefault();
            ouvrirModalConnexion();
        });
    }
    // ---------- Catalogue : recherche en direct, filtres, tri ----------
    const grille = document.querySelector(".shop-grid");

    if (grille) {
        const chips = document.querySelectorAll(".chip");
        const champ = document.querySelector(".shop-search input");
        const barre = document.querySelector(".shop-toolbar");
        const compteur = document.getElementById("countValue");
        const vide = document.getElementById("filterEmpty");

        // Une fiche par produit, avec les données utiles pour filtrer et trier
        const produits = Array.from(grille.querySelectorAll(".card")).map(function (carte, i) {
            const nom = carte.querySelector("h3");
            const texte = [".card-brand", "h3", ".card-desc"].map(function (s) {
                const el = carte.querySelector(s);
                return el ? el.textContent : "";
            }).join(" ");

            return {
                carte: carte,
                ordre: i,
                marque: carte.dataset.marque || "",
                nom: normaliser(nom ? nom.textContent : ""),
                texte: normaliser(texte),
                prix: lirePrix(carte)
            };
        });

        const etat = {
            marque: "all",
            recherche: champ ? champ.value : "",
            tri: "default"
        };

        // Affiche seulement les produits qui correspondent à la marque et au texte
        function appliquer() {
            const mot = normaliser(etat.recherche);
            let visibles = 0;

            produits.forEach(function (p) {
                const okMarque = etat.marque === "all" || p.marque === etat.marque;
                const okTexte = mot === "" || p.texte.indexOf(mot) !== -1;
                const afficher = okMarque && okTexte;

                p.carte.hidden = !afficher;

                if (afficher) {
                    visibles++;
                }
            });

            if (compteur) {
                compteur.textContent = visibles;
            }

            if (vide) {
                vide.hidden = visibles !== 0 || produits.length === 0;
            }
        }

        // Réordonne les cartes dans la grille
        function trier() {
            const ordre = produits.slice().sort(function (a, b) {
                if (etat.tri === "prix-asc") {
                    return a.prix - b.prix;
                }
                if (etat.tri === "prix-desc") {
                    return b.prix - a.prix;
                }
                if (etat.tri === "nom") {
                    return a.nom.localeCompare(b.nom, "fr");
                }
                return a.ordre - b.ordre;
            });

            ordre.forEach(function (p) {
                grille.insertBefore(p.carte, vide);
            });
        }

        function activerChip(chip) {
            chips.forEach(function (c) {
                c.classList.remove("active");
            });
            chip.classList.add("active");
        }

        // Filtres par marque
        chips.forEach(function (chip) {
            chip.addEventListener("click", function () {
                activerChip(chip);
                etat.marque = chip.dataset.marque;
                appliquer();
            });
        });

        // Recherche en direct pendant la frappe
        if (champ) {
            champ.addEventListener("input", function () {
                etat.recherche = champ.value;
                appliquer();
            });
        }

        // Liste déroulante de tri (créée ici, pas besoin de modifier la JSP)
        let select = null;

        if (barre && produits.length > 1) {
            select = document.createElement("select");
            select.className = "shop-sort";
            select.setAttribute("aria-label", "Trier les produits");

            [["default", "Trier : pertinence"],
                ["prix-asc", "Prix croissant"],
                ["prix-desc", "Prix décroissant"],
                ["nom", "Nom A - Z"]].forEach(function (o) {
                const option = document.createElement("option");
                option.value = o[0];
                option.textContent = o[1];
                select.appendChild(option);
            });

            select.addEventListener("change", function () {
                etat.tri = select.value;
                trier();
            });

            const compte = barre.querySelector(".shop-count");
            barre.insertBefore(select, compte);
        }

        // Message quand aucun produit ne correspond + bouton de remise à zéro
        if (vide) {
            const titre = vide.querySelector("h3");
            if (titre) {
                titre.textContent = "Aucun produit ne correspond à votre sélection";
            }

            const reset = document.createElement("a");
            reset.href = "#";
            reset.textContent = "Réinitialiser les filtres";
            reset.addEventListener("click", function (event) {
                event.preventDefault();

                etat.marque = "all";
                etat.recherche = "";
                etat.tri = "default";

                if (champ) {
                    champ.value = "";
                }
                if (select) {
                    select.value = "default";
                }
                if (chips.length) {
                    activerChip(chips[0]);
                }

                trier();
                appliquer();
            });
            vide.appendChild(reset);
        }

        // Raccourcis clavier : "/" pour chercher, Échap pour effacer
        document.addEventListener("keydown", function (event) {
            const actif = document.activeElement;
            const tag = actif ? actif.tagName : "";

            if (event.key === "/" && champ && !/INPUT|TEXTAREA|SELECT/.test(tag)) {
                event.preventDefault();
                champ.focus();
                champ.select();
            }

            if (event.key === "Escape" && champ && actif === champ) {
                champ.value = "";
                etat.recherche = "";
                appliquer();
                champ.blur();
            }
        });

        appliquer();
    }

    // ---------- Ombre de l'en-tête et bouton « haut de page » ----------
    const toTop = document.createElement("button");
    toTop.type = "button";
    toTop.className = "to-top";
    toTop.setAttribute("aria-label", "Remonter en haut de la page");
    toTop.textContent = "\u2191";
    toTop.addEventListener("click", function () {
        window.scrollTo({top: 0, behavior: "smooth"});
    });
    document.body.appendChild(toTop);

    function surScroll() {
        const y = window.scrollY || document.documentElement.scrollTop;

        if (header) {
            header.classList.toggle("scrolled", y > 8);
        }
        toTop.classList.toggle("show", y > 500);
    }

    window.addEventListener("scroll", surScroll, {passive: true});
    surScroll();

    // ---------- Message reçu du serveur (cas sans JavaScript) ----------
    if (toast && toast.dataset.flash) {
        showToast(toast.dataset.flash, toast.dataset.ok === "true");
    }

})();