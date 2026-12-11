document.addEventListener("DOMContentLoaded", function () {

    const recherche = document.getElementById("recherche");
    const budget = document.getElementById("budget");

    function normaliser(texte) {
        return texte.toLowerCase()
            .normalize("NFD")
            .replace(/[\u0300-\u036f]/g, "");
    }

    function filtrer() {
        const texte = normaliser(recherche.value);
        const prixMax = Number(budget.value);

        document.querySelectorAll(".destination").forEach(function (carte) {
            const nom = normaliser(carte.dataset.nom);
            const prix = Number(carte.dataset.prix);

            carte.hidden = !(nom.includes(texte) && prix <= prixMax);
        });
    }

    if (recherche && budget) {
        recherche.addEventListener("input", filtrer);
        budget.addEventListener("change", filtrer);
    }

    const voyageurs = document.getElementById("voyageurs");
    const total = document.getElementById("total");

    if (voyageurs && total) {
        const prix = Number(total.dataset.prix);

        voyageurs.addEventListener("input", function () {
            const nombre = Number(voyageurs.value);
            total.textContent = nombre >= 1 && nombre <= 20
                ? prix * nombre
                : 0;
        });
    }

    const dateDepart = document.getElementById("date_depart");

    if (dateDepart) {
        const date = new Date();
        const annee = date.getFullYear();
        const mois = String(date.getMonth() + 1).padStart(2, "0");
        const jour = String(date.getDate()).padStart(2, "0");

        dateDepart.min = `${annee}-${mois}-${jour}`;
    }

});
