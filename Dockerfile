# ---- Image de base : Python officiel, variante "slim" (~50 Mo au lieu de ~1 Go)
FROM python:3.11-slim

# ---- Réglages Python adaptés aux conteneurs
# PYTHONDONTWRITEBYTECODE : pas de fichiers .pyc inutiles dans l'image
# PYTHONUNBUFFERED       : les logs sortent immédiatement (visibles avec docker logs)
# APP_VERSION            : version affichée par la route GET /
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_VERSION=1.0.0

# ---- Dossier de travail dans le conteneur (créé s'il n'existe pas)
WORKDIR /app

# ---- 1) Dépendances d'abord
# Cette couche reste en CACHE tant que requirements.txt ne change pas :
# le long "pip install" n'est pas relancé à chaque modification du code.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# ---- 2) Code ensuite
# Modifier main.py ne relance PAS l'installation des dépendances.
COPY . .

# ---- Sécurité : utilisateur sans privilèges
# Le conteneur ne tourne pas en administrateur (root).
# chown : appuser doit pouvoir écrire dans /app (SQLite y crée local.db).
RUN useradd --create-home appuser && chown -R appuser /app
USER appuser

# ---- Documentation du port écouté par l'API
# EXPOSE n'ouvre rien à lui seul : c'est l'option -p (ou "ports:" dans Compose) qui publie le port.
EXPOSE 8000

# ---- Commande lancée au démarrage du conteneur (une seule CMD par Dockerfile)
# Forme JSON : pas de shell intermédiaire.
# 0.0.0.0 : écouter sur toutes les interfaces, sinon l'API serait
# injoignable depuis ton navigateur.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]