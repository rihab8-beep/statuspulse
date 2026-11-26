# StatusPulse : contrat d'API

Base URL en local : `http://localhost:8000`
Format : JSON (`Content-Type: application/json`)

## Valeurs autorisées

- `current_status` d'un service : `UP`, `DEGRADED`, `DOWN`
- `severity` d'un incident : `minor`, `major`, `critical`
- `status` d'un incident : `active`, `resolved`

## Règle métier (gérée par le backend)

- Création d'un incident : `minor` → service `DEGRADED`, `major` ou `critical` → service `DOWN`.
- Résolution : s'il ne reste aucun incident actif sur le service, il repasse à `UP`.
- `updated_at` du service est mis à jour à chaque changement.

## Objets

### Service
    {
      "id": 1,
      "name": "Paiement",
      "current_status": "UP",
      "updated_at": "2026-11-26T10:00:00Z"
    }

### Incident
    {
      "id": 1,
      "service_id": 1,
      "title": "Erreur carte bancaire",
      "severity": "major",
      "status": "active",
      "created_at": "2026-11-26T12:30:00Z",
      "resolved_at": null
    }

## Routes

### GET /services
Liste tous les services. Réponse 200 : tableau de Service.

### POST /services
Crée un service. Corps : `{ "name": "Paiement" }`
Réponse 201 : le Service créé (statut initial `UP`).

### GET /incidents
Liste les incidents (les plus récents d'abord). Réponse 200 : tableau d'Incident.
Filtre optionnel : `?service_id=1`

### POST /incidents
Déclare un incident. Corps :
    { "service_id": 1, "title": "Erreur carte bancaire", "severity": "major" }
Réponse 201 : l'Incident créé. Le service associé est mis à jour.

### PATCH /incidents/:id/resolve
Résout un incident. Pas de corps.
Réponse 200 : l'Incident mis à jour (`status: resolved`, `resolved_at` rempli).

### GET /health
Réponse 200 : `{ "status": "ok" }`

## Erreurs
Format : `{ "error": "message" }`
- 400 : données invalides
- 404 : ressource introuvable