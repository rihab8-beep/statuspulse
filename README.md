# StatusPulse

Tableau de bord pour surveiller l'état des services d'un projet (comme status.github.com).
Chaque service a un statut **UP**, **DEGRADED** ou **DOWN**. On peut déclarer un incident
sur un service (son statut change automatiquement), puis le résoudre.

## Architecture

```
Navigateur ──► status-ui (nginx, :3000) ──► incident-api (FastAPI, :8000) ──► status-db (PostgreSQL)
```

| Brique | Dossier | Technologie |
|---|---|---|
| Frontend | `frontend/` | HTML / CSS / JavaScript servis par nginx |
| Backend | `backend/` | FastAPI (Python) |
| Base de données | `db/` | PostgreSQL 16 |

Le contrat entre frontend et backend est décrit dans [API.md](API.md).

## Prérequis

- Docker Desktop (avec WSL 2 sous Windows)
- Git

## Démarrage

```powershell
git clone https://github.com/rihab8-beep/statuspulse.git
cd statuspulse
Copy-Item .env.example .env
```

Ouvre `.env` et remplace `changeme` par un mot de passe (le même dans `POSTGRES_PASSWORD`
et dans `DATABASE_URL`). Puis :

```powershell
docker compose up -d --build
docker compose ps
```

Au bout d'une minute, `status-db` et `incident-api` doivent être `healthy`.

## Accès

| Service | URL |
|---|---|
| Application | http://localhost:3000 |
| API | http://localhost:8000 |
| Santé de l'API | http://localhost:8000/health |

## Commandes utiles

| Action | Commande |
|---|---|
| Voir l'état | `docker compose ps` |
| Voir les logs | `docker compose logs -f backend` |
| Arrêter (données conservées) | `docker compose down` |
| Tout réinitialiser (efface la base) | `docker compose down -v` |
| Reconstruire après une modification | `docker compose up -d --build` |

## Tests

```powershell
python backend\tests\smoke_test.py
powershell -ExecutionPolicy Bypass -File scripts\check.ps1
```

Le test automatique crée un service `smoke-...` à chaque exécution. Pour retrouver les
3 services d'origine : `docker compose down -v` puis `docker compose up -d --build`.

## Dépannage

| Problème | Solution |
|---|---|
| `port is already allocated` | Un autre programme utilise 3000, 8000 ou 5433. Arrête-le, puis `docker compose down` et `docker compose up -d`. |
| `password authentication failed` | Mot de passe différent entre `POSTGRES_PASSWORD` et `DATABASE_URL`, ou ancien volume : `docker compose down -v` puis relancer. |
| Bandeau bleu « Backend non joint » | Le backend est arrêté ou injoignable : ouvrir http://localhost:8000/health. |
| Modification de `init.sql` sans effet | Le script ne s'exécute qu'à la création du volume : `docker compose down -v` puis `up -d --build`. |

## Équipe

| Rôle | Responsabilité |
|---|---|
| Frontend | Interface web |
| Backend | API REST et règles métier |
| Base de données | Schéma SQL et données initiales |
| Intégration | Docker Compose, liaison des services, tests, livraison |