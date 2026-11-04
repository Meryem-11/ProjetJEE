
function confirmerSuppression() {
    return confirm("Voulez-vous vraiment supprimer cet utilisateur ?");
}

// Apercu de la photo selectionnee dans le formulaire des articles

document.addEventListener("DOMContentLoaded", function () {

    const inputImage = document.getElementById("image");
    const imagePreview = document.getElementById("imagePreview");
    const imagePlaceholder = document.getElementById("imagePlaceholder");

    if (!inputImage || !imagePreview || !imagePlaceholder) {
        return;
    }

    inputImage.addEventListener("change", function () {

        const fichier = this.files[0];

        if (!fichier) {
            return;
        }

        if (!fichier.type.startsWith("image/")) {
            alert("Veuillez selectionner une image.");
            this.value = "";
            return;
        }

        if (fichier.size > 5 * 1024 * 1024) {
            alert("La taille de l'image ne doit pas depasser 5 Mo.");
            this.value = "";
            return;
        }

        const lecteur = new FileReader();

        lecteur.onload = function (event) {
            imagePreview.src = event.target.result;
            imagePreview.classList.remove("preview-hidden");
            imagePreview.classList.add("preview-visible");

            imagePlaceholder.classList.add("preview-hidden");
        };

        lecteur.readAsDataURL(fichier);
    });

});
