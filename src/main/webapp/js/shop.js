// shop.js : catalogue (ajout au panier, filtres) + messages du panier

(function () {
    "use strict";

    const toast = document.getElementById("toast");
    const badge = document.getElementById("cartBadge");
    const cartLink = document.getElementById("cartLink");
    let toastTimer;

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

    // ---------- Ajout au panier sans recharger la page ----------
    document.querySelectorAll(".js-add-form").forEach(function (form) {

        form.addEventListener("submit", function (event) {
            event.preventDefault();

            const bouton = form.querySelector("button");
            const carte = form.closest(".card");

            bouton.disabled = true;

            fetch(form.getAttribute("action"), {
                method: "POST",
                credentials: "same-origin",
                headers: {
                    "X-Requested-With": "fetch",
                    "Content-Type": "application/x-www-form-urlencoded"
                },
                body: new URLSearchParams(new FormData(form)).toString()
            })
                .then(function (res) {
                    return res.json().then(function (data) {
                        return {status: res.status, data: data};
                    });
                })
                .then(function (r) {
                    // Pas connecté : on envoie vers la page de login
                    if (r.status === 401) {
                        showToast(r.data.message, false);
                        setTimeout(function () {
                            window.location.href = document.body.dataset.login;
                        }, 1200);
                        return;
                    }

                    showToast(r.data.message, r.data.ok);

                    if (r.data.ok) {
                        setBadge(r.data.count);
                        flyToCart(carte);
                    }
                })
                .catch(function () {
                    showToast("Une erreur est survenue. Réessayez.", false);
                })
                .finally(function () {
                    bouton.disabled = false;
                });
        });
    });

    // ---------- Filtres par marque ----------
    const chips = document.querySelectorAll(".chip");
    const cartes = document.querySelectorAll(".card");
    const compteur = document.getElementById("countValue");
    const vide = document.getElementById("filterEmpty");

    chips.forEach(function (chip) {

        chip.addEventListener("click", function () {

            chips.forEach(function (c) {
                c.classList.remove("active");
            });
            chip.classList.add("active");

            const marque = chip.dataset.marque;
            let visibles = 0;

            cartes.forEach(function (carte) {
                const afficher = marque === "all" || carte.dataset.marque === marque;
                carte.hidden = !afficher;

                if (afficher) {
                    visibles++;
                }
            });

            if (compteur) {
                compteur.textContent = visibles;
            }

            if (vide) {
                vide.hidden = visibles !== 0;
            }
        });
    });

    // ---------- Message reçu du serveur (cas sans JavaScript) ----------
    if (toast && toast.dataset.flash) {
        showToast(toast.dataset.flash, toast.dataset.ok === "true");
    }

})();