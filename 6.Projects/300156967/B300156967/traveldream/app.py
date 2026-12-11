from flask import Flask, render_template, request, redirect, url_for, session, abort
import sqlite3
import secrets
import os
from pathlib import Path

app = Flask(__name__)
app.secret_key = os.environ.get("SECRET_KEY") or secrets.token_hex(32)

DB = Path(__file__).resolve().parent / "database.db"

destinations = [
    {"id": 1, "nom": "Maldives", "prix": 1499, "image": "maldives.jpg", "description": "Plages paradisiaques et eau turquoise."},
    {"id": 2, "nom": "Dubai", "prix": 1299, "image": "dubai.jpg", "description": "Luxe, desert et architecture moderne."},
    {"id": 3, "nom": "Paris", "prix": 899, "image": "paris.jpg", "description": "Culture, gastronomie et romantisme."},
    {"id": 4, "nom": "Grece", "prix": 1199, "image": "grece.jpg", "description": "Iles magnifiques et histoire antique."},
    {"id": 5, "nom": "Bali", "prix": 1399, "image": "bali.jpg", "description": "Nature tropicale et temples."},
    {"id": 6, "nom": "Turquie", "prix": 999, "image": "turquie.jpg", "description": "Culture et paysages exceptionnels."}
]

def connexion():
    db = sqlite3.connect(DB)
    db.row_factory = sqlite3.Row
    return db

def init_db():
    with connexion() as db:
        db.execute("""
            CREATE TABLE IF NOT EXISTS reservations (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                proprietaire TEXT NOT NULL,
                nom TEXT NOT NULL,
                email TEXT NOT NULL,
                destination TEXT NOT NULL,
                date_depart TEXT NOT NULL,
                voyageurs INTEGER NOT NULL,
                total INTEGER NOT NULL
            )
        """)

@app.before_request
def identifier_client():
    if "client" not in session:
        session["client"] = secrets.token_hex(24)
    if "csrf" not in session:
        session["csrf"] = secrets.token_hex(24)
    if request.method == "POST":
        if not secrets.compare_digest(
            request.form.get("csrf", ""), session["csrf"]
        ):
            abort(400)

@app.route("/")
def accueil():
    return render_template("index.html", destinations=destinations)

@app.route("/destinations")
def catalogue():
    return render_template("destinations.html", destinations=destinations)

@app.route("/reservation/<int:id>", methods=["GET", "POST"])
def reservation(id):
    destination = next(
        (d for d in destinations if d["id"] == id), None
    )
    if destination is None:
        abort(404)

    if request.method == "POST":
        nom = request.form.get("nom", "").strip()
        email = request.form.get("email", "").strip()
        date_depart = request.form.get("date_depart", "")
        voyageurs = request.form.get("voyageurs", type=int)

        from datetime import date
        try:
            valide = date.fromisoformat(date_depart) >= date.today()
        except ValueError:
            valide = False

        if not nom or "@" not in email or not valide or not voyageurs or not 1 <= voyageurs <= 20:
            abort(400)

        total = destination["prix"] * voyageurs

        with connexion() as db:
            db.execute("""
                INSERT INTO reservations
                (proprietaire, nom, email, destination,
                 date_depart, voyageurs, total)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, (
                session["client"], nom, email,
                destination["nom"], date_depart,
                voyageurs, total
            ))

        return redirect(url_for("mes_reservations"))

    return render_template(
        "reservation.html", destination=destination
    )

@app.route("/mes-reservations")
def mes_reservations():
    with connexion() as db:
        reservations = db.execute(
            "SELECT * FROM reservations WHERE proprietaire = ?",
            (session["client"],)
        ).fetchall()

    return render_template(
        "mes_reservations.html", reservations=reservations
    )

@app.route("/annuler/<int:id>", methods=["POST"])
def annuler(id):
    with connexion() as db:
        db.execute(
            "DELETE FROM reservations WHERE id = ? AND proprietaire = ?",
            (id, session["client"])
        )
    return redirect(url_for("mes_reservations"))

@app.route("/contact")
def contact():
    return render_template("contact.html")

init_db()

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=8000)
