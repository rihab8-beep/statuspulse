const API_URL = window.APP_CONFIG?.API_URL || 'http://localhost:8000';

const MOCK_SERVICES = [
  { id: 1, name: 'Catalogue Web', current_status: 'UP', updated_at: '2026-11-28T10:00:00Z' },
  {
    id: 2,
    name: 'Service Paiement',
    current_status: 'DEGRADED',
    updated_at: '2026-11-28T10:15:00Z',
  },
  { id: 3, name: 'Base Utilisateurs', current_status: 'DOWN', updated_at: '2026-11-28T10:20:00Z' },
];

const MOCK_INCIDENTS = [
  {
    id: 101,
    service_id: 3,
    service_name: 'Base Utilisateurs',
    title: 'Timeout de connexion sur le pool principal',
    severity: 'CRITICAL',
    status: 'OPEN',
    created_at: '2026-11-28T10:20:00Z',
    resolved_at: null,
  },
  {
    id: 102,
    service_id: 2,
    service_name: 'Service Paiement',
    title: 'Latence élevée sur la passerelle carte',
    severity: 'MEDIUM',
    status: 'OPEN',
    created_at: '2026-11-28T10:15:00Z',
    resolved_at: null,
  },
];

let useMockFallback = false;
let mockServices = structuredClone(MOCK_SERVICES);
let mockIncidents = structuredClone(MOCK_INCIDENTS);

const servicesGrid = document.getElementById('services-grid');
const serviceSelect = document.getElementById('service-select');
const incidentsList = document.getElementById('incidents-list');
const incidentForm = document.getElementById('incident-form');
const refreshBtn = document.getElementById('refresh-btn');
const bannerAlert = document.getElementById('banner-alert');

function showBanner(message) {
  bannerAlert.textContent = message;
  bannerAlert.classList.remove('hidden');
}

function hideBanner() {
  bannerAlert.classList.add('hidden');
}

function formatDate(isoString) {
  if (!isoString) return '';
  const date = new Date(isoString);
  return Number.isNaN(date.getTime()) ? isoString : date.toLocaleString('fr-FR');
}

function renderServices(services) {
  servicesGrid.innerHTML = '';

  const previous = serviceSelect.value;
  serviceSelect.innerHTML = '';

  if (!services.length) {
    servicesGrid.innerHTML = '<p class="empty-state">Aucun service enregistré.</p>';
    return;
  }

  for (const service of services) {
    const card = document.createElement('article');
    card.className = 'service-card';

    const info = document.createElement('div');
    const nameEl = document.createElement('div');
    nameEl.className = 'service-name';
    nameEl.textContent = service.name;

    const metaEl = document.createElement('div');
    metaEl.className = 'service-meta';
    metaEl.textContent = service.updated_at
      ? `MAJ : ${formatDate(service.updated_at)}`
      : `ID #${service.id}`;

    info.append(nameEl, metaEl);

    const badge = document.createElement('span');
    const safeStatus = ['UP', 'DEGRADED', 'DOWN'].includes(service.current_status)
      ? service.current_status
      : 'UP';
    badge.className = `badge status-${safeStatus}`;
    badge.textContent = safeStatus;

    card.append(info, badge);
    servicesGrid.appendChild(card);

    const option = document.createElement('option');
    option.value = service.id;
    option.textContent = service.name;
    serviceSelect.appendChild(option);
  }
  if (previous) serviceSelect.value = previous;
}

function renderIncidents(incidents, services) {
  incidentsList.innerHTML = '';

  if (!incidents.length) {
    incidentsList.innerHTML = '<p class="empty-state">Aucun incident enregistré.</p>';
    return;
  }

  const serviceMap = new Map(services.map((s) => [String(s.id), s.name]));

  for (const incident of incidents) {
    const item = document.createElement('div');
    const isResolved = incident.status === 'RESOLVED';
    item.className = `incident-item ${isResolved ? 'resolved' : ''}`;

    const details = document.createElement('div');
    const title = document.createElement('div');
    title.className = 'incident-title';
    title.textContent = incident.title;

    const svcName =
      incident.service_name ||
      serviceMap.get(String(incident.service_id)) ||
      `Service #${incident.service_id}`;
    const sub = document.createElement('div');
    sub.className = 'incident-sub';
    sub.textContent = `${svcName} • Gravité : ${incident.severity} • État : ${incident.status} • Créé : ${formatDate(incident.created_at)}`;

    details.append(title, sub);
    item.appendChild(details);

    if (!isResolved) {
      const resolveBtn = document.createElement('button');
      resolveBtn.type = 'button';
      resolveBtn.className = 'btn btn-resolve';
      resolveBtn.textContent = 'Résoudre';
      resolveBtn.addEventListener('click', () => handleResolveIncident(incident.id));
      item.appendChild(resolveBtn);
    }

    incidentsList.appendChild(item);
  }
}

async function loadDashboard() {
  try {
    const [svcRes, incRes] = await Promise.all([
      fetch(`${API_URL}/services`),
      fetch(`${API_URL}/incidents`),
    ]);

    if (!svcRes.ok || !incRes.ok) {
      throw new Error('Réponse HTTP invalide du backend');
    }

    const services = await svcRes.json();
    const incidents = await incRes.json();

    useMockFallback = false;
    hideBanner();
    renderServices(services);
    renderIncidents(incidents, services);
  } catch {
    useMockFallback = true;
    showBanner(`Backend non joint (${API_URL}) : affichage des données de démonstration locales.`);
    renderServices(mockServices);
    renderIncidents(mockIncidents, mockServices);
  }
}

async function apiError(res) {
  let msg = `Erreur API (${res.status})`;
  try {
    const data = await res.json();
    
    if (data.error) msg = data.error;
    
  } catch {}
      // Keep the default HTTP error message if the response is not valid JSON.
  return new Error(msg);
}

async function handleCreateIncident(event) {
  event.preventDefault();

  const serviceId = Number(serviceSelect.value);
  const title = document.getElementById('incident-title').value.trim();
  const severity = document.getElementById('incident-severity').value;

  if (!title) return;

  if (useMockFallback) {
    const targetService = mockServices.find((s) => s.id === serviceId);
    mockIncidents.unshift({
      id: Date.now(),
      service_id: serviceId,
      service_name: targetService ? targetService.name : `Service #${serviceId}`,
      title,
      severity,
      status: 'OPEN',
      created_at: new Date().toISOString(),
      resolved_at: null,
    });
    if (targetService) {
      targetService.current_status = severity === 'CRITICAL' ? 'DOWN' : 'DEGRADED';
      targetService.updated_at = new Date().toISOString();
    }
    incidentForm.reset();
    await loadDashboard();
    return;
  }

  try {
    const res = await fetch(`${API_URL}/incidents`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ service_id: serviceId, title, severity }),
    });

    if (!res.ok) {
      throw await apiError(res);
    }

    incidentForm.reset();
    await loadDashboard();
  } catch (err) {
    showBanner(`Impossible de créer l'incident : ${err.message}`);
  }
}

async function handleResolveIncident(incidentId) {
  if (useMockFallback) {
    const inc = mockIncidents.find((i) => i.id === incidentId);
    if (inc) {
      inc.status = 'RESOLVED';
      inc.resolved_at = new Date().toISOString();
      const remainingOpen = mockIncidents.some(
        (i) => i.service_id === inc.service_id && i.status === 'OPEN'
      );
      const svc = mockServices.find((s) => s.id === inc.service_id);
      if (svc && !remainingOpen) {
        svc.current_status = 'UP';
        svc.updated_at = new Date().toISOString();
      }
    }
    await loadDashboard();
    return;
  }

  try {
    const res = await fetch(`${API_URL}/incidents/${incidentId}/resolve`, {
      method: 'PATCH',
    });

    if (!res.ok) {
      throw await apiError(res);
    }

    await loadDashboard();
  } catch (err) {
    showBanner(`Impossible de résoudre l'incident : ${err.message}`);
  }
}

incidentForm.addEventListener('submit', handleCreateIncident);
refreshBtn.addEventListener('click', loadDashboard);

loadDashboard();
setInterval(loadDashboard, 10000);
