#!/usr/bin/env python3
"""Test de bout en bout de l'API (sans dépendance : bibliothèque standard).

Usage : python backend\\tests\\smoke_test.py [URL_API]   (défaut : http://localhost:8000)
Code de sortie : 0 si tout passe, 1 sinon.
"""
import json
import sys
import time
import urllib.error
import urllib.request

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000").rstrip("/")
results = []


def call(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(
        BASE + path, data=data, method=method,
        headers={"Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            return r.status, json.loads(r.read() or "null")
    except urllib.error.HTTPError as e:
        raw = e.read()
        try:
            return e.code, json.loads(raw)
        except ValueError:
            return e.code, raw.decode(errors="replace")


def check(name, ok, detail=""):
    ok = bool(ok)
    results.append(ok)
    print(f"[{'PASS' if ok else 'FAIL'}] {name}" + ("" if ok else f"  -> {detail}"))


def service_status(sid):
    _, services = call("GET", "/services")
    return next((s["current_status"] for s in services if s["id"] == sid), None)


try:
    code, body = call("GET", "/health")
    check("GET /health répond 200 et {'status': 'ok'}", code == 200 and body == {"status": "ok"}, (code, body))
except OSError as e:
    print(f"[FAIL] API injoignable sur {BASE} : {e}")
    sys.exit(1)

name = f"smoke-{int(time.time())}"
code, svc = call("POST", "/services", {"name": name})
check("POST /services -> 201, statut initial UP", code == 201 and svc.get("current_status") == "UP", (code, svc))
sid = svc.get("id")

code, inc1 = call("POST", "/incidents", {"service_id": sid, "title": "Lenteurs", "severity": "minor"})
check("POST /incidents minor -> 201, service DEGRADED", code == 201 and inc1.get("service_status") == "DEGRADED", (code, inc1))
check("GET /services reflète DEGRADED", service_status(sid) == "DEGRADED", service_status(sid))

code, inc2 = call("POST", "/incidents", {"service_id": sid, "title": "Panne totale", "severity": "major"})
check("POST /incidents major -> 201, service DOWN", code == 201 and inc2.get("service_status") == "DOWN", (code, inc2))
check("GET /services reflète DOWN", service_status(sid) == "DOWN", service_status(sid))

code, res2 = call("PATCH", f"/incidents/{inc2.get('id')}/resolve")
check("Résoudre major -> 200, service retombe à DEGRADED (minor encore actif)",
      code == 200 and res2.get("service_status") == "DEGRADED" and res2.get("resolved_at"), (code, res2))

code, body = call("PATCH", f"/incidents/{inc2.get('id')}/resolve")
check("Résoudre deux fois -> 400", code == 400, (code, body))

code, res1 = call("PATCH", f"/incidents/{inc1.get('id')}/resolve")
check("Résoudre le dernier incident -> service UP", code == 200 and res1.get("service_status") == "UP", (code, res1))
check("GET /services reflète UP", service_status(sid) == "UP", service_status(sid))

code, hist = call("GET", f"/incidents?service_id={sid}")
check("GET /incidents?service_id= -> 2 incidents dans l'historique",
      code == 200 and isinstance(hist, list) and len(hist) == 2, (code, hist))

code, _ = call("PATCH", "/incidents/999999999/resolve")
check("Résoudre un incident inconnu -> 404", code == 404, code)
code, _ = call("POST", "/incidents", {"service_id": 999999999, "title": "x", "severity": "minor"})
check("Incident sur service inconnu -> 404", code == 404, code)
code, _ = call("POST", "/incidents", {"service_id": sid, "title": "x", "severity": "NIMPORTE"})
check("Gravité invalide -> 400", code == 400, code)

print(f"\n{sum(results)}/{len(results)} tests réussis")
print(f"Service de test créé : id={sid}, name={name}")
sys.exit(0 if all(results) else 1)